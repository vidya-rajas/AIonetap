mod app;
mod engine;
mod plan;
#[cfg(test)]
mod tests;
mod view;
use app::{Action, App, Mode};
use crossterm::{
    cursor::{Hide, Show},
    event::{
        self, DisableMouseCapture, EnableMouseCapture, Event, KeyCode, KeyEventKind, MouseButton,
        MouseEventKind,
    },
    execute,
    terminal::{self, EnterAlternateScreen, LeaveAlternateScreen},
};
use ratatui::{backend::CrosstermBackend, prelude::*};
use std::{
    env,
    io::{self, IsTerminal, Write},
    process::ExitCode,
};

fn leave() {
    let _ = execute!(
        io::stdout(),
        DisableMouseCapture,
        Show,
        LeaveAlternateScreen
    );
    let _ = terminal::disable_raw_mode();
}
struct Screen;
impl Drop for Screen {
    fn drop(&mut self) {
        leave();
    }
}

fn license_text() -> String {
    [
        include_str!("../../LICENSE"),
        include_str!("../../CC-Switch-LICENSE.txt"),
        include_str!("../../licenses/CC-Switch-CLI-MIT.txt"),
        include_str!("../../licenses/Scoop.txt"),
        include_str!("../../licenses/llama.cpp-MIT.txt"),
        include_str!("../../licenses/Qwen3-Apache-2.0.txt"),
        include_str!("../../licenses/TUI-Windows.txt"),
    ]
    .join("\n\n")
}

// A separate screen lifetime per task gives interactive children an ordinary
// console with normal input, scrollback, cursor and Ctrl+C handling.
fn pick(app: &mut App) -> io::Result<Option<engine::Job>> {
    terminal::enable_raw_mode()?;
    let _guard = Screen;
    execute!(io::stdout(), EnterAlternateScreen, EnableMouseCapture, Hide)?;
    let mut term = Terminal::new(CrosstermBackend::new(io::stdout()))?;
    term.clear()?;
    loop {
        let mut hit = view::Hit::default();
        term.draw(|f| hit = view::draw(f, app))?;
        app.scroll = app.scroll.min(hit.max_scroll);
        let action = loop {
            match event::read()? {
                Event::Key(k) if k.kind == KeyEventKind::Press => {
                    if hit.area.is_empty()
                        && !matches!(k.code, KeyCode::Esc | KeyCode::Char('q' | 'Q' | 'c'))
                    {
                        continue;
                    }
                    break app.key(k);
                }
                Event::Resize(..) => {
                    term.clear()?;
                    break None;
                }
                Event::Mouse(m) if app.mode == Mode::Browse && !hit.area.is_empty() => {
                    match m.kind {
                        MouseEventKind::ScrollDown => app.shift(1),
                        MouseEventKind::ScrollUp => app.shift(-1),
                        MouseEventKind::Down(MouseButton::Left) => {
                            let point = Position::new(m.column, m.row);
                            let i = if let Some((_, index)) =
                                hit.cards.iter().find(|(card, _)| card.contains(point))
                            {
                                *index
                            } else if hit.area.contains(point) {
                                let Some(&Some(index)) =
                                    hit.rows.get((m.row - hit.area.y) as usize)
                                else {
                                    continue;
                                };
                                index
                            } else {
                                continue;
                            };
                            if i == app.page().pos {
                                break app.selected();
                            }
                            if i < app.page().visible().len() {
                                app.current().pos = i;
                                app.scroll = 0;
                            }
                        }
                        _ => continue,
                    }
                    break None;
                }
                _ => continue,
            }
        };
        if let Some(a) = action {
            if matches!(a, Action::Quit) {
                return Ok(None);
            }
            if let Some(mut job) = app.dispatch(a) {
                if !app.mirror.is_empty() {
                    job = job.with("STARTAI_MIRROR", &app.mirror);
                }
                return Ok(Some(job));
            }
        }
    }
}
fn run() -> io::Result<ExitCode> {
    let mut preview = env::var("STARTAI_PREVIEW").as_deref() == Ok("1");
    let mut direct = None;
    let mut args = env::args().skip(1);
    while let Some(arg) = args.next() {
        match arg.as_str() {
            "--preview" => preview = true,
            "--version" | "-V" => {
                println!("startAIonetap {}", env!("CARGO_PKG_VERSION"));
                return Ok(ExitCode::SUCCESS);
            }
            "--licenses" => {
                print!("{}", license_text());
                return Ok(ExitCode::SUCCESS);
            }
            "--help" | "-h" => {
                println!("startAIonetap [--preview] [--run ID] [--licenses]\n双击或无参数启动界面。--preview 仅预览。\n模块 ID  {}",include_str!("../../site/routes.json").trim());
                return Ok(ExitCode::SUCCESS);
            }
            "--run" => {
                direct = Some(
                    args.next()
                        .ok_or_else(|| io::Error::other("请指定模块 ID"))?,
                )
            }
            _ => return Err(io::Error::other("未知参数，使用 --help 查看用法")),
        }
    }
    if let Some(id) = direct {
        let ids: Vec<String> = serde_json::from_str(include_str!("../../site/routes.json"))?;
        if !ids.contains(&id) {
            return Err(io::Error::other("未知模块"));
        }
        let status = engine::run(&engine::Job::new(&id), preview)?;
        return Ok(if status.success() {
            ExitCode::SUCCESS
        } else {
            ExitCode::FAILURE
        });
    }
    if !io::stdin().is_terminal() || !io::stdout().is_terminal() {
        return Err(io::Error::other("请双击程序或在交互终端中运行。"));
    }
    let original = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |info| {
        leave();
        original(info);
    }));
    let mut app = App::new(preview);
    while let Some(job) = pick(&mut app)? {
        println!(
            "\n  startAIonetap   /   {}{}\n",
            job.id,
            if preview { "   [预览模式]" } else { "" }
        );
        let result = engine::run(&job, preview);
        let failed = !result.as_ref().is_ok_and(|s| s.success());
        let status = match result {
            Ok(s) if s.success() => {
                if preview {
                    "预览结束".into()
                } else {
                    "已返回菜单".into()
                }
            }
            Ok(s) => format!("模块退出 · {s}"),
            Err(e) => format!("启动失败 · {e}"),
        };
        println!("\n  {status}");
        print!("  按 Enter 返回菜单  ");
        io::stdout().flush()?;
        if io::stdin().read_line(&mut String::new())? == 0 {
            break;
        }
        app.status = status;
        app.scan();
        if failed {
            app.failed(job);
        }
    }
    Ok(ExitCode::SUCCESS)
}
fn main() -> ExitCode {
    run().unwrap_or_else(|e| {
        eprintln!("startAIonetap · {e}");
        ExitCode::FAILURE
    })
}

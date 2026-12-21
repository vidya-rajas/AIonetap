use super::*;
use crossterm::event::{KeyCode as K, KeyEvent, KeyModifiers};
use ratatui::backend::TestBackend;
fn press(a: &mut App, k: K) -> Option<engine::Job> {
    let action = a.key(KeyEvent::new(k, KeyModifiers::NONE))?;
    a.dispatch(action)
}
fn type_in(a: &mut App, text: &str) {
    for c in text.chars() {
        press(a, K::Char(c));
    }
}
fn render(a: &App, w: u16, h: u16) -> String {
    let mut term = Terminal::new(TestBackend::new(w, h)).unwrap();
    term.draw(|f| {
        view::draw(f, a);
    })
    .unwrap();
    let buf = term.backend().buffer();
    (0..h)
        .map(|y| (0..w).map(|x| buf[(x, y)].symbol()).collect::<String>())
        .collect::<Vec<_>>()
        .join("\n")
}
#[test]
fn screens() {
    let mut a = App::new(true);
    for (w, h) in [(1, 1), (41, 13), (42, 15), (56, 21), (80, 24), (120, 30)] {
        assert!(render(&a, w, h).contains("startAIonetap") || w < 14);
    }
    for key in ['1', '2', '3', '4', '5', '6', '7', '8', '9'] {
        let mut a = App::new(true);
        press(&mut a, K::Char(key));
        assert!(render(&a, 90, 26).contains("Enter"));
    }
    let demo = press(&mut a, K::Enter).unwrap();
    assert_eq!(demo.id, "ideas");
    assert_eq!(demo.options[0].1, "hello");
    press(&mut a, K::Down);
    press(&mut a, K::Down);
    press(&mut a, K::Down);
    assert_eq!(press(&mut a, K::Enter).unwrap().id, "local");
    assert_eq!(a.pages.len(), 1);
    press(&mut a, K::Tab);
    press(&mut a, K::Char('5'));
    press(&mut a, K::Down);
    assert_eq!(press(&mut a, K::Enter).unwrap().options[0].1, "claude");
}

#[test]
fn novice_cards_fill_the_screen() {
    let app = App::new(false);
    let mut terminal = Terminal::new(TestBackend::new(100, 26)).unwrap();
    let mut hit = view::Hit::default();
    terminal
        .draw(|frame| hit = view::draw(frame, &app))
        .unwrap();
    assert_eq!(hit.cards.len(), 8);
    assert_eq!(hit.cards[0].1, 0);
    assert_eq!(hit.cards[0].0.height, 4);
    assert!(hit.cards[0]
        .0
        .contains(Position::new(hit.cards[0].0.x + 2, hit.cards[0].0.y + 1)));
    let rendered = render(&app, 100, 26);
    let compact = rendered.replace(' ', "");
    for label in [
        "按回车或点绿色卡片开始",
        "帮我问第一句",
        "帮我写代码",
        "我已有 API 密钥",
        "全部工具",
        "只需三步",
        "鼠标单击",
    ] {
        assert!(
            compact.contains(&label.replace(' ', "")),
            "missing {label}\n{rendered}"
        );
    }
}

#[test]
fn novice_card_borders_fit_narrow_terminals() {
    for width in [80, 90, 100, 120] {
        let app = App::new(false);
        let mut terminal = Terminal::new(TestBackend::new(width, 24)).unwrap();
        let mut hit = view::Hit::default();
        terminal
            .draw(|frame| hit = view::draw(frame, &app))
            .unwrap();
        assert_eq!(hit.cards.len(), 8, "width {width}");
        let buffer = terminal.backend().buffer();
        for (card, _) in &hit.cards {
            assert_eq!(buffer[(card.x, card.y)].symbol(), "╭", "width {width}");
            assert_eq!(
                buffer[(card.x + card.width - 1, card.y)].symbol(),
                "╮",
                "top border overflows at width {width}"
            );
            assert_eq!(
                buffer[(card.x + card.width - 1, card.y + card.height - 1)].symbol(),
                "╯",
                "bottom border overflows at width {width}"
            );
        }
    }
}
#[test]
fn directory_and_cloud() {
    let mut a = App::new(true);
    press(&mut a, K::Tab);
    type_in(&mut a, "2/OPENROUTER");
    assert_eq!(a.page().visible().len(), 1);
    press(&mut a, K::Enter);
    press(&mut a, K::Enter);
    assert!(a.status.contains("https://openrouter.ai/settings/keys"));
    press(&mut a, K::Down);
    press(&mut a, K::Enter);
    assert!(a.status.contains("openrouter.ai/models"));
    let mut a = App::new(true);
    press(&mut a, K::Tab);
    type_in(&mut a, "6");
    press(&mut a, K::Enter);
    type_in(&mut a, "example.org/v1");
    assert!(press(&mut a, K::Enter).is_none());
    assert_eq!(
        press(&mut a, K::Enter).unwrap().options[0].1,
        "https://example.org/v1"
    );
}
#[test]
fn zero_hits_and_recovery() {
    let mut a = App::new(true);
    press(&mut a, K::Tab);
    type_in(&mut a, "2/nonexistent.invalid.zzz");
    assert_eq!(a.page().visible().len(), 0);
    press(&mut a, K::Down);
    assert!(a.selected().is_none());
    press(&mut a, K::Esc);
    assert!(a.page().visible().len() > 1);
    press(&mut a, K::End);
    press(&mut a, K::Down);
    assert_eq!(a.page().pos, 0);
}
#[test]
fn mirror_selection() {
    let mut a = App::new(true);
    a.dispatch(Action::Manager("npm".into()));
    let job = press(&mut a, K::Enter).unwrap();
    assert_eq!(job.options[0].1, "npm");
    assert!(job.options[1].1.starts_with("https://"));
    press(&mut a, K::End);
    assert_eq!(press(&mut a, K::Enter).unwrap().options[1].1, "restore");
}
#[test]
fn links() {
    for bad in [
        "file://",
        "a",
        "no.t:44",
        "http://foo.site",
        "https://-bad.io",
        "a.b.com:65536",
        "a.b.com:0",
        "a.com/#key",
        "user@x.com",
        "a.com/?key",
        "a.com/;dir",
        "a.com\\x",
        "127.0.0.1",
        "a.com\nx",
    ] {
        assert!(engine::https(bad).is_none(), "{bad}");
    }
    let v: serde_json::Value = serde_json::from_str(include_str!("../../catalog.json")).unwrap();
    for p in v["providers"].as_array().unwrap() {
        for key in ["entry", "models", "claude", "codex"] {
            let url = p[key].as_str().unwrap();
            if !url.is_empty() {
                assert_eq!(engine::https(url).as_deref(), Some(url));
            }
        }
    }
}

#[test]
fn bundled_licenses_are_discoverable() {
    let text = license_text();
    for notice in [
        "MIT + NO CLAUDE License (MITNC-1.0)",
        "MIT License",
        "Copyright (c) 2025 saladday",
        "Apache License",
        "Windows x64 · Rust dependencies",
    ] {
        assert!(
            text.contains(notice),
            "missing bundled license notice {notice}"
        );
    }
}

// Optional fixture for reproducible screenshots without launching a child task.
#[test]
fn export_home_frame() {
    let Some(path) = std::env::var_os("STARTAI_TEST_FRAME") else {
        return;
    };
    let mut app = App::new(false);
    if let Ok(keys) = std::env::var("STARTAI_FRAME_KEYS") {
        type_in(&mut app, &keys);
    }
    let mut term = Terminal::new(TestBackend::new(100, 26)).unwrap();
    term.draw(|f| {
        view::draw(f, &app);
    })
    .unwrap();
    let buf = term.backend().buffer();
    fn rgb(c: Color) -> String {
        match c {
            Color::Rgb(r, g, b) => format!("#{r:02x}{g:02x}{b:02x}"),
            _ => String::new(),
        }
    }
    let rows: Vec<Vec<_>> = (0..26)
        .map(|y| {
            (0..100)
                .map(|x| {
                    let c = &buf[(x, y)];
                    (
                        c.symbol(),
                        rgb(c.fg),
                        rgb(c.bg),
                        c.modifier.contains(Modifier::BOLD),
                    )
                })
                .collect()
        })
        .collect();
    std::fs::write(path, serde_json::to_vec(&rows).unwrap()).unwrap();
}

#[test]
fn mirror_preferences() {
    let mut a = App::new(true);
    type_in(&mut a, "mgitee.com/my-org/my-project/releases/download/v1/");
    press(&mut a, K::Enter);
    assert_eq!(
        a.mirror,
        "https://gitee.com/my-org/my-project/releases/download/v1"
    );
    assert_eq!(engine::mirror_url("https://api.github.com/releases"), None);
    assert_eq!(engine::mirror_url("https://example.org/a?token=test"), None);
    type_in(&mut a, "m");
    a.input.clear();
    press(&mut a, K::Enter);
    assert!(a.mirror.is_empty());
}

#[cfg(windows)]
#[test]
fn scoop_navigation() {
    let mut app = App::new(true);
    press(&mut app, K::Tab);
    type_in(&mut app, "s");
    assert_eq!(app.page().items.len(), 8);
    for choice in [
        "status", "switch", "codex", "claude", "node", "pi", "omp", "dsh",
    ] {
        let job = press(&mut app, K::Enter).unwrap();
        assert_eq!(job.id, "scoop");
        assert_eq!(job.options[0], ("STARTAI_SCOOP_APP", choice.to_string()));
        press(&mut app, K::Down);
    }
    press(&mut app, K::Esc);
    assert_eq!(press(&mut app, K::Char('1')).unwrap().id, "switch");
}

#[test]
fn assistant_choices() {
    let mut app = App::new(true);
    press(&mut app, K::Tab);
    type_in(&mut app, "5");
    assert_eq!(app.page().items.len(), 5);
    for name in ["codex", "claude", "pi", "omp", "dsh"] {
        let job = press(&mut app, K::Enter).unwrap();
        assert_eq!(job.id, "code");
        assert_eq!(job.options[0].1, name);
        press(&mut app, K::Down);
    }
    app.dispatch(Action::Manager("scoop".into()));
    let job = press(&mut app, K::Enter).unwrap();
    assert_eq!(job.options[1].1, "https://mirror.nju.edu.cn/git/scoop/");
}

#[test]
fn guide_and_recovery() {
    let mut app = App::new(true);
    assert!(app.beginner);
    press(&mut app, K::Tab);
    assert!(!app.beginner);
    assert!(app.page().items.len() >= 11);
    press(&mut app, K::Char('9'));
    assert!(app.beginner);
    app.dispatch(Action::Module("ideas".into()));
    press(&mut app, K::Enter);
    assert!(app.page().items.len() >= 6);
    press(&mut app, K::Down);
    let task = press(&mut app, K::Enter).unwrap();
    assert_eq!(task.options[0].1, "thanks");
    app.failed(task.with("STARTAI_MIRROR", "https://old.example.org"));
    press(&mut app, K::Down);
    press(&mut app, K::Enter);
    type_in(&mut app, "gitee.com/demo/files");
    press(&mut app, K::Enter);
    assert_eq!(app.mirror, "https://gitee.com/demo/files");
    press(&mut app, K::Up);
    let retry = press(&mut app, K::Enter).unwrap();
    assert_eq!(
        retry.options,
        vec![("STARTAI_STARTER", String::from("thanks"))]
    );
    assert_eq!(app.page().pos, 1);
    press(&mut app, K::Esc);
    assert_eq!(app.page().pos, 0);
    type_in(&mut app, "t");
    assert_eq!(app.page().title, "挑一个本机示例");
}

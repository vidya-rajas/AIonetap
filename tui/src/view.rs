use crate::app::{Action, App, Mode};
use ratatui::{
    prelude::*,
    widgets::{Block, BorderType, Clear, Paragraph, Wrap},
};
const BG: Color = Color::Rgb(12, 19, 31);
const PANEL: Color = Color::Rgb(20, 31, 48);
const INK: Color = Color::Rgb(225, 234, 247);
const MUTED: Color = Color::Rgb(155, 176, 202);
const MINT: Color = Color::Rgb(92, 228, 194);
const AMBER: Color = Color::Rgb(254, 203, 130);
const BLUE: Color = Color::Rgb(145, 182, 255);
fn fill(f: &mut Frame, a: Rect, color: Color) {
    f.render_widget(Block::new().bg(color), a);
}
fn write(f: &mut Frame, a: Rect, line: impl Into<String>, fg: Color) {
    f.render_widget(Paragraph::new(line.into()).fg(fg), a);
}
fn row(a: Rect, n: u16) -> Rect {
    Rect::new(a.x, a.y + n, a.width, 1)
}
fn inset(a: Rect, x: u16, y: u16) -> Rect {
    a.inner(Margin {
        horizontal: x,
        vertical: y,
    })
}
fn modal(f: &mut Frame, title: &str, body: &str, h: u16) {
    let a = f.area();
    let w = (a.width - 4).min(68);
    let h = h.min(a.height - 2);
    let b = Rect::new((a.width - w) / 2, (a.height - h) / 2, w, h);
    f.render_widget(Clear, b);
    fill(f, b, PANEL);
    let inside = inset(b, 2, 1);
    write(f, row(inside, 0), title, MINT);
    let body_area = Rect::new(
        inside.x,
        inside.y + 2,
        inside.width,
        inside.height.saturating_sub(2),
    );
    f.render_widget(
        Paragraph::new(body).fg(INK).wrap(Wrap { trim: false }),
        body_area,
    );
}
#[derive(Default)]
pub struct Hit {
    pub area: Rect,
    pub rows: Vec<Option<usize>>,
    pub cards: Vec<(Rect, usize)>,
    pub max_scroll: u16,
}

fn draw_guide(f: &mut Frame, area: Rect, app: &App) -> Hit {
    let items = app.page().visible();
    let columns = 2usize;
    let gap = 2u16;
    let card_width = (area.width.saturating_sub(gap) / 2).max(1);
    let card_height = 4u16;
    let rows = area.height / card_height;
    let row_start = app.page().pos / columns;
    let visible_rows = rows.max(1) as usize;
    let first_row = row_start.saturating_sub(visible_rows.saturating_sub(1));
    let last_row = (first_row + visible_rows).min(items.len().div_ceil(columns));
    let mut hit = Hit {
        area,
        ..Hit::default()
    };
    let base_y = area.y;
    for grid_row in first_row..last_row {
        for col in 0..columns {
            let index = grid_row * columns + col;
            let Some(item) = items.get(index) else {
                continue;
            };
            let card = Rect::new(
                area.x + col as u16 * (card_width + gap),
                base_y + (grid_row - first_row) as u16 * card_height,
                card_width,
                card_height,
            );
            let selected = index == app.page().pos;
            let (symbol, subline) = match &item.action {
                Action::Run(j) if j.id == "ideas" => (
                    "01",
                    if app.plan.installed {
                        "本机模型已就绪"
                    } else {
                        &item.tag
                    },
                ),
                Action::Module(id) if id == "code" => ("02", "选助手 · 选项目文件夹"),
                Action::Module(id) if id == "cloud" => ("03", "连接服务 · 可能收费"),
                Action::Module(id) if id == "local" => ("04", "本机聊天 · 无需账号"),
                Action::Module(id) if id == "ideas" => ("05", "6 个日常小任务"),
                Action::Module(id) if id == "providers" => ("06", "查登录入口 · 看模型"),
                Action::Module(id) if id == "doctor" => ("07", "检查内存和磁盘"),
                _ => ("08", "软件工具和设置"),
            };
            let bg = if selected {
                Color::Rgb(28, 68, 65)
            } else {
                PANEL
            };
            let edge = if selected {
                MINT
            } else {
                Color::Rgb(52, 69, 87)
            };
            f.render_widget(
                Block::new()
                    .border_type(BorderType::Rounded)
                    .border_style(Style::new().fg(edge))
                    .style(Style::new().bg(bg)),
                card,
            );
            let inner = inset(card, 2, 0);
            write(
                f,
                row(card, 0),
                if selected {
                    "╭━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━╮"
                } else {
                    "╭──────────────────────────────────────────────────╮"
                },
                edge,
            );
            write(
                f,
                row(inner, 0),
                format!("{}  {}", symbol, item.title),
                if selected { MINT } else { INK },
            );
            write(
                f,
                row(inner, 1),
                if matches!(&item.action, Action::Run(j) if j.id == "ideas") {
                    subline
                } else {
                    subline
                },
                MUTED,
            );
            write(
                f,
                row(card, card.height.saturating_sub(1)),
                if selected {
                    "╰━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━╯"
                } else {
                    "╰──────────────────────────────────────────────────╯"
                },
                edge,
            );
            hit.cards.push((card, index));
        }
    }
    if area.height >= 18 {
        write(
            f,
            row(area, 16),
            "  只需三步  选卡片  →  回车  →  按提示操作",
            MINT,
        );
    }
    let frame = f.area();
    write(
        f,
        row(frame, frame.height.saturating_sub(2)),
        if app.preview {
            "预览中 · 不会安装或连接网站"
        } else {
            "任何时候都可以按 Esc 返回，按 Q 退出"
        },
        MUTED,
    );
    f.render_widget(
        Paragraph::new(" ↑↓ 选择卡片     Enter 开始     鼠标单击     ? 帮助 ")
            .bg(PANEL)
            .fg(MINT),
        row(frame, frame.height.saturating_sub(1)),
    );
    hit
}

pub fn draw(f: &mut Frame, app: &App) -> Hit {
    let a = f.area();
    fill(f, a, BG);
    if a.width < 42 || a.height < 15 {
        write(f, row(a, 0), "startAIonetap", MINT);
        if a.height > 1 {
            write(f, row(a, 1), "请放大到 42 × 15 以上   Q 退出", AMBER);
        }
        return Hit::default();
    }
    let a = inset(a, 2, 0);
    let pg = app.page();
    let visible = pg.visible();
    let active = visible.get(pg.pos);
    let total = visible.len();
    let wide = a.width >= 73;
    let badge = if app.preview {
        " 预览模式 "
    } else if !app.mirror.is_empty() {
        " 自定义镜像 "
    } else if app.plan.installed {
        " 本机已安装 "
    } else if app.plan.cached {
        " 本地离线包 "
    } else {
        " 镜像优先 "
    };
    let mut head = vec![
        Span::styled(" ▰ ", Style::new().fg(BG).bg(MINT)),
        " startAIonetap ".fg(INK).bold(),
        format!(" v{} ", env!("CARGO_PKG_VERSION")).fg(MUTED),
    ];
    if wide {
        head.push(
            format!(
                "     {}  /  {} ",
                std::env::consts::OS,
                std::env::consts::ARCH
            )
            .fg(MUTED),
        );
    }
    f.render_widget(Line::from(head), row(a, 1));
    f.render_widget(
        Line::from(badge.fg(if app.preview { AMBER } else { MINT }).bg(PANEL)).right_aligned(),
        row(a, 1),
    );
    let crumb = if app.pages.len() > 1 && wide {
        format!(
            "{}   /   {}",
            if app.beginner {
                "新机向导"
            } else {
                "全部工具"
            },
            pg.title
        )
    } else {
        pg.title.clone()
    };
    let search = app.mode == Mode::Search || !pg.query.is_empty();
    let label = if search {
        format!(
            " /  {}{}   ·   {} 项",
            pg.query,
            if app.mode == Mode::Search { "_" } else { "" },
            total
        )
    } else {
        format!(
            " {}    {:02} / {:02}",
            crumb,
            if total == 0 { 0 } else { pg.pos + 1 },
            total
        )
    };
    write(f, row(a, 3), label, if search { AMBER } else { BLUE });
    if app.beginner
        && app.pages.len() == 1
        && !search
        && app.mode == Mode::Browse
        && wide
        && a.height >= 23
    {
        write(
            f,
            row(a, 4),
            "  按回车或点绿色卡片开始 · 点其他卡片选择 · 绿色代表当前选择",
            MUTED,
        );
        return draw_guide(
            f,
            Rect::new(a.x, 5, a.width, a.height.saturating_sub(8)),
            app,
        );
    }
    let body = Rect::new(a.x, 5, a.width, a.height - 8);
    let [menu, pane] = if wide {
        Layout::horizontal([
            Constraint::Length((a.width * 39 / 100).clamp(28, 44)),
            Constraint::Min(0),
        ])
        .spacing(2)
        .areas(body)
    } else {
        Layout::vertical([Constraint::Percentage(48), Constraint::Fill(1)])
            .spacing(1)
            .areas(body)
    };
    fill(f, menu, PANEL);
    let margin = if menu.height > 10 && (app.pages.len() != 1 || menu.height >= 17) {
        1
    } else {
        0
    };
    let list = inset(menu, 0, margin);
    let len = list.height as usize;
    let start = pg
        .pos
        .saturating_sub(len / 2)
        .min(total.saturating_sub(len));
    let grouped = app.pages.len() == 1
        && !search
        && total + visible.iter().filter(|it| !it.section.is_empty()).count() * 2 <= len;
    let mut hit = Hit {
        area: list,
        rows: Vec::new(),
        cards: Vec::new(),
        max_scroll: 0,
    };
    if total == 0 {
        write(f, row(list, 0), "  没有匹配项，Esc 清空", AMBER);
    }
    for (i, item) in visible.iter().enumerate().skip(start).take(len) {
        let selected = i == pg.pos;
        if grouped && !item.section.is_empty() {
            hit.rows.push(None);
            write(
                f,
                row(list, hit.rows.len() as u16),
                format!("   {}", item.section),
                BLUE,
            );
            hit.rows.push(None);
        }
        let y = row(list, hit.rows.len() as u16);
        hit.rows.push(Some(i));
        let prefix = if selected { " > " } else { "   " };
        let key = if app.pages.len() == 1 && !app.beginner {
            if let Some(key) = item.shortcut {
                format!("{key}  ")
            } else {
                format!("{}  ", item.num)
            }
        } else {
            String::new()
        };
        let text = Line::from(vec![
            format!("{prefix}{key}").fg(if selected { BG } else { MUTED }),
            item.title.clone().fg(if selected { BG } else { INK }),
        ]);
        let style = if selected {
            Style::new().bg(MINT).bold()
        } else {
            Style::new()
        };
        f.render_widget(Paragraph::new(text).style(style), y);
    }
    if let Some(it) = active {
        let compact = pane.height < 9;
        let mut lines = vec![Line::from(vec![
            it.title.clone().fg(INK).bold(),
            format!("   {}", it.tag).fg(MINT),
        ])];
        if !compact {
            lines.push(Line::raw(""))
        }
        for s in it.summary.lines() {
            lines.push(Line::from(s.to_string().fg(INK)));
        }
        if !it.note.is_empty() {
            if !compact {
                lines.push(Line::raw(""))
            }
            for s in it.note.lines() {
                lines.push(Line::from(s.to_string().fg(MUTED)));
            }
        }
        if wide && pane.height > 14 && app.pages.len() == 1 && !app.beginner {
            lines.push(Line::raw(""));
            let tools = if app.tools.is_empty() {
                "暂未检测到常用工具".into()
            } else {
                app.tools.join("  ")
            };
            lines.push(Line::from("系统命令".fg(BLUE)));
            lines.push(Line::from(tools.fg(MUTED)));
        }
        let action = match &it.action {
            Action::Run(j) if j.id == "ideas" => {
                if app.plan.installed {
                    "开始本机示范"
                } else {
                    "查看安装计划"
                }
            }
            Action::Retry(_) => "重试",
            Action::SetMirror => "设置镜像",
            Action::Toggle => "打开全部工具",
            Action::Run(_) => "运行模块",
            Action::Open(_) => "打开网页",
            Action::Custom(_) => "输入地址",
            Action::Module(id)
                if !matches!(
                    id.as_str(),
                    "code" | "cloud" | "quick" | "providers" | "mirrors" | "ideas" | "scoop"
                ) =>
            {
                "运行模块"
            }
            Action::None => "仅供查看",
            _ => "进入选择",
        };
        let hint = if pg.directory {
            "  / 搜索站名或域名"
        } else {
            ""
        };
        let remaining = pane
            .height
            .saturating_sub(if pane.height >= 6 { 1 } else { 0 });
        let para = Paragraph::new(lines).wrap(Wrap { trim: false });
        let max_scroll = (para.line_count(pane.width) as u16).saturating_sub(remaining);
        hit.max_scroll = max_scroll;
        let scroll = app.scroll.min(max_scroll);
        f.render_widget(
            para.scroll((scroll, 0)),
            Rect {
                height: remaining,
                ..pane
            },
        );
        if pane.height >= 6 {
            write(
                f,
                row(pane, pane.height - 1),
                if max_scroll > 0 {
                    format!("PgUp/Dn  详情 {}/{}", scroll + 1, max_scroll + 1)
                } else if action == "仅供查看" {
                    action.into()
                } else {
                    format!("Enter  {action}{hint}")
                },
                BLUE,
            );
        }
    }
    let status = if !app.status.is_empty() {
        app.status.clone()
    } else if app.mode == Mode::Search {
        "键入关键词筛选   ↑↓ 选择   Enter 进入   Esc 清空".into()
    } else if app.preview {
        "预览中 · 不下载、不写配置、不打开站点".into()
    } else if !wide {
        "PgUp/Dn 查看详情".into()
    } else if app.pages.len() == 1 {
        if app.beginner {
            "Tab 全部工具    / 搜索工具    M 下载镜像    ? 帮助".into()
        } else {
            "Tab 新机向导    1–9 / S / T 直达    M 下载镜像    ? 帮助".into()
        }
    } else {
        "Esc 返回上一层    / 搜索    ? 快捷键".into()
    };
    write(
        f,
        row(a, a.height - 2),
        status,
        if !app.status.is_empty() || app.preview {
            AMBER
        } else {
            MUTED
        },
    );
    let keys = if wide {
        " ↑↓ 选择     Enter 确认     Esc 返回     Q 退出 "
    } else {
        " ↑↓ 选择  Enter 确认  / 搜索  ? 帮助 "
    };
    f.render_widget(
        Paragraph::new(keys).bg(PANEL).fg(MINT),
        row(a, a.height - 1),
    );
    match app.mode {
        Mode::Help=>modal(f,"操作指南   /   按任意键关闭","↑ ↓ 或 J K   移动选择，Home / End 跳转\nEnter 或 →   进入选项，Esc 返回\nTab          新机向导 / 全部工具\n1 到 9       工作台模块    S  Scoop    T  示例\n/            搜索，Esc 清空\nPgUp / PgDn  滚动右侧详情\n鼠标滚轮移动，单击选中，再次单击进入\nM 下载镜像   Q 退出程序",13),
        Mode::Mirror=>{
            let msg=if app.status.is_empty(){"输入 Gitee 发行附件目录或 HTTPS 镜像目录。"}else{&app.status};
            let tail=&app.input[app.input.len().saturating_sub(62)..];
            modal(f,"下载镜像   /   仅本次生效",&format!("{msg}\n自动追加文件名，留空恢复默认。\n\n> {tail}_\n\nEnter 保存    Esc 取消"),13);
        }
        Mode::Address(cloud)=>{
            let msg=if app.status.is_empty(){"仅填域名和路径，请勿粘贴密钥。"}else{&app.status};
            let tail:String=app.input.chars().rev().take(76).collect::<String>().chars().rev().collect();
            modal(f,if cloud{"输入 API 根地址"}else{"输入站点网址"},&format!("{msg}\n\n> {tail}_\n\nEnter 核对地址    Esc 取消"),12);
        }
        _=>{}
    }
    hit
}

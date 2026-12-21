use crate::engine::{self, Job};
use crossterm::event::{KeyCode as K, KeyEvent, KeyModifiers as Mod};
use serde::Deserialize;
use std::collections::HashMap;

#[derive(Deserialize)]
struct Guide {
    rank: u32,
    label: String,
}
#[derive(Deserialize)]
struct Starter {
    id: String,
    title: String,
    prompt: String,
    followup: String,
}
fn starters() -> Vec<Starter> {
    serde_json::from_str(include_str!("../../starters.json")).unwrap()
}
#[derive(Deserialize)]
pub struct Module {
    guide: Option<Guide>,
    shortcut: Option<char>,
    pub id: String,
    title: String,
    #[serde(default)]
    label: String,
    #[serde(default)]
    section: String,
    #[serde(default)]
    tag: String,
    #[serde(default)]
    summary: String,
    #[serde(default)]
    note: String,
}
#[derive(Deserialize)]
struct Assistant {
    cmd: String,
    title: String,
    tag: String,
    summary: String,
    note: String,
}
fn assistants() -> Vec<Assistant> {
    serde_json::from_str(include_str!("../../assistants.json")).expect("assistants.json")
}
#[derive(Deserialize)]
struct Provider {
    name: String,
    category: String,
    entry: String,
    models: String,
    claude: String,
    codex: String,
    example: String,
}
#[derive(Deserialize)]
struct Catalog {
    providers: Vec<Provider>,
    mirrors: HashMap<String, Vec<(String, String)>>,
}
#[derive(Clone, Debug)]
pub enum Action {
    Module(String),
    Run(Job),
    Provider(usize),
    Manager(String),
    Open(String),
    Custom(bool),
    None,
    Toggle,
    Retry(Job),
    SetMirror,
    Quit,
}
#[derive(Clone)]
pub struct Item {
    pub num: usize,
    pub shortcut: Option<char>,
    pub section: String,
    pub title: String,
    pub tag: String,
    pub summary: String,
    pub note: String,
    pub action: Action,
}
impl Item {
    fn new(title: &str, tag: &str, summary: &str, note: &str, action: Action) -> Self {
        Self {
            num: 0,
            shortcut: None,
            section: String::new(),
            title: title.into(),
            tag: tag.into(),
            summary: summary.into(),
            note: note.into(),
            action,
        }
    }
}
pub struct Page {
    pub title: String,
    pub items: Vec<Item>,
    pub pos: usize,
    pub query: String,
    pub directory: bool,
}
impl Page {
    fn new(title: &str, mut items: Vec<Item>) -> Self {
        for (i, m) in items.iter_mut().enumerate() {
            if m.num == 0 {
                m.num = i + 1;
            }
        }
        Self {
            title: title.into(),
            items,
            pos: 0,
            query: String::new(),
            directory: false,
        }
    }
    pub fn visible(&self) -> Vec<&Item> {
        let q = self.query.to_lowercase();
        self.items
            .iter()
            .filter(|it| {
                q.is_empty()
                    || format!("{} {} {}", it.title, it.tag, it.summary)
                        .to_lowercase()
                        .contains(&q)
            })
            .collect()
    }
}
#[derive(PartialEq, Clone, Copy)]
pub enum Mode {
    Browse,
    Search,
    Address(bool),
    Mirror,
    Help,
}
pub struct App {
    modules: Vec<Module>,
    catalog: Catalog,
    pub pages: Vec<Page>,
    pub mode: Mode,
    pub input: String,
    pub status: String,
    pub preview: bool,
    pub plan: crate::plan::Plan,
    pub beginner: bool,
    pub mirror: String,
    pub tools: Vec<&'static str>,
    pub scroll: u16,
}
impl App {
    pub fn new(preview: bool) -> Self {
        let modules: Vec<Module> =
            serde_json::from_str(include_str!("../../modules.json")).expect("modules.json");
        let catalog: Catalog =
            serde_json::from_str(include_str!("../../catalog.json")).expect("catalog.json");
        let mut app = Self {
            modules,
            catalog,
            pages: vec![],
            mode: Mode::Browse,
            input: String::new(),
            mirror: String::new(),
            status: String::new(),
            preview,
            plan: Default::default(),
            beginner: true,
            tools: vec![],
            scroll: 0,
        };
        app.scan();
        app
    }
    pub fn scan(&mut self) {
        self.tools = [
            "scoop", "npm", "pnpm", "pip", "pip3", "git", "node", "codex", "claude", "pi", "omp",
            "dsh", "tar", "curl",
        ]
        .into_iter()
        .filter(|s| engine::present(s))
        .collect();
        self.plan = crate::plan::Plan::scan(self.tools.contains(&"tar"));
        self.beginner &= self.modules.iter().any(|m| m.id == "quick");
        self.rebuild();
        for page in self.pages.iter_mut().skip(1) {
            for it in &mut page.items {
                if let Action::Run(job) = &it.action {
                    if job.id == "code" {
                        if let Some((_, id)) = job.options.first() {
                            it.tag = self.plan.tool(id, self.tools.contains(&id.as_str()));
                        }
                    }
                    if job.id == "ideas" {
                        it.tag = self.plan.badge();
                    }
                }
            }
        }
    }
    fn example(&self, s: Starter) -> Item {
        Item::new(
            &s.title,
            &self.plan.badge(),
            &format!("本机示范，无需账号或付费。请核对回答。\n\n「{}」", s.prompt),
            &format!("可以追问  {}\n输入 /exit 返回。", s.followup),
            Action::Run(Job::new("ideas").with("STARTAI_STARTER", &s.id)),
        )
    }
    fn rebuild(&mut self) {
        let mut home: Vec<_> = self
            .modules
            .iter()
            .enumerate()
            .map(|(i, m)| self.module_item(m, i + 1))
            .collect();
        let title = if self.beginner {
            let mut routes: Vec<_> = self
                .modules
                .iter()
                .zip(home)
                .filter_map(|(m, mut it)| {
                    let g = m.guide.as_ref()?;
                    it.title = g.label.clone();
                    it.section.clear();
                    Some((g.rank, it))
                })
                .collect();
            routes.sort_by_key(|r| r.0);
            let mut demo = self.example(starters().remove(0));
            demo.section = if self.plan.installed {
                "本机对话"
            } else {
                "第一次使用"
            }
            .into();
            if let Some(it) = routes
                .iter_mut()
                .find(|(_, it)| matches!(&it.action,Action::Module(id) if id=="code"))
            {
                it.1.section = "连接更多服务".into();
            }
            if let Some(it) = routes
                .iter_mut()
                .find(|(_, it)| matches!(&it.action,Action::Module(id) if id=="doctor"))
            {
                it.1.section = "维护与设置".into();
            }
            demo.note = format!(
                "{}\n\n试着追问「再简短一点」。输入 /exit 返回。",
                self.plan.details()
            );
            home = vec![demo];
            home.extend(routes.into_iter().map(|(_, it)| it));
            let all = Item::new(
                "全部工具",
                "Tab",
                "管理服务商、软件源、独立组件和 Scoop。",
                "数字 1 到 9 直达模块，S 管理包，T 看示例。再次按 Tab 回到新机向导。",
                Action::Toggle,
            );
            home.push(all);
            "今天想用 AI 做什么？"
        } else {
            if self.modules.iter().any(|m| m.id == "quick") {
                home.sort_by_key(|i| !matches!(&i.action, Action::Module(id) if id=="quick"));
            }
            "全部工具"
        };
        let mut page = Page::new(title, home);
        if let Some(old) = self.pages.first_mut() {
            page.query = old.query.clone();
            page.pos = old.pos.min(page.visible().len().saturating_sub(1));
            *old = page;
        } else {
            self.pages.push(page);
        }
    }
    fn toggle(&mut self) {
        self.pages.truncate(1);
        self.current().query.clear();
        self.current().pos = 0;
        self.scroll = 0;
        self.beginner = !self.beginner && self.modules.iter().any(|m| m.id == "quick");
        self.rebuild();
    }
    pub fn failed(&mut self, mut job: Job) {
        if !matches!(
            job.id.as_str(),
            "local" | "ideas" | "code" | "cloud" | "switch"
        ) {
            return;
        }
        job.options.retain(|(k, _)| *k != "STARTAI_MIRROR");
        let mut items = vec![
            Item::new(
                "重试刚才的任务",
                "保留选择",
                "修复提示中的问题后重试。已安装的组件会自动复用。",
                "离线文件校验失败时，请先替换损坏文件。",
                Action::Retry(job),
            ),
            Item::new(
                "更换下载镜像",
                "仅本次",
                "输入 Gitee 发行附件目录或 HTTPS 目录，保存后选择重试。",
                "本地缓存始终优先。离线模式下不会联网。",
                Action::SetMirror,
            ),
        ];
        if self.modules.iter().any(|m| m.id == "doctor") {
            items.push(Item::new(
                "检查这台电脑",
                "只读",
                "查看空间、内存和组件状态。",
                "按 Esc 回到原来的页面。",
                Action::Run(Job::new("doctor")),
            ));
        }
        self.push("任务未完成 · 选择下一步", items);
    }
    fn module_item(&self, m: &Module, num: usize) -> Item {
        let mut item = Item::new(
            if m.label.is_empty() {
                &m.title
            } else {
                &m.label
            },
            &m.tag,
            &m.summary,
            &m.note,
            Action::Module(m.id.clone()),
        );
        if m.id == "providers" {
            item.tag = format!("{} 个预设", self.catalog.providers.len());
        }
        if m.id == "local" || m.id == "ideas" {
            item.tag = self.plan.badge();
            item.note = format!("{}\n输入 /exit 返回。", self.plan.details());
        }
        item.section = m.section.clone();
        item.num = num;
        item.shortcut = m.shortcut;
        item
    }
    pub fn page(&self) -> &Page {
        self.pages.last().unwrap()
    }
    pub fn current(&mut self) -> &mut Page {
        self.pages.last_mut().unwrap()
    }
    pub fn selected(&self) -> Option<Action> {
        self.page()
            .visible()
            .get(self.page().pos)
            .map(|it| it.action.clone())
    }
    pub fn shift(&mut self, delta: isize) {
        let len = self.page().visible().len();
        if len > 0 {
            self.current().pos =
                (self.page().pos as isize + delta).rem_euclid(len as isize) as usize;
        }
        self.scroll = 0;
    }
    fn push(&mut self, title: &str, items: Vec<Item>) {
        self.pages.push(Page::new(title, items));
    }
    fn directory(&mut self, cloud: bool) {
        let mut items = vec![Item::new(
            if cloud {
                "输入 API 根地址"
            } else {
                "自定义站点"
            },
            "HTTPS",
            if cloud {
                "例如 api.example.org/v1"
            } else {
                "例如 example.org 或 https://example.org/console"
            },
            "此处仅填写地址，禁止输入密钥。",
            Action::Custom(cloud),
        )];
        for (idx, p) in self.catalog.providers.iter().enumerate() {
            if cloud && p.codex.is_empty() {
                continue;
            }
            let tag = if p.category == "aggregator" {
                "聚合平台"
            } else {
                "第三方中转"
            };
            let mut details = if cloud {
                format!("{}\n仅支持 Chat Completions，请核实接口和费用。", p.codex)
            } else {
                format!("{}\n回车查看登录入口和模型信息。", p.entry)
            };
            if !p.example.is_empty() {
                details.push_str(&format!("\n模型示例  {}", p.example));
            }
            let action = if cloud {
                Action::Run(Job::new("cloud").with("STARTAI_ENDPOINT", &p.codex))
            } else {
                Action::Provider(idx)
            };
            items.push(Item::new(
                &p.name,
                tag,
                &details,
                "请核对域名。第三方站点自行运营，预设不代表推荐。",
                action,
            ));
        }
        self.push(
            if cloud {
                "云端对话 · 选择接口"
            } else {
                "中转站与模型"
            },
            items,
        );
        self.current().directory = true;
    }
    fn provider(&mut self, i: usize) {
        let p = &self.catalog.providers[i];
        let mut items = vec![Item::new(
            "登录并创建密钥",
            "浏览器",
            &p.entry,
            "在服务商网站登录并查看令牌管理。请自行核实域名与费用。",
            Action::Open(p.entry.clone()),
        )];
        if !p.models.is_empty() {
            items.push(Item::new(
                "查看模型列表",
                "浏览器",
                &p.models,
                "可用权限以服务商控制台为准。",
                Action::Open(p.models.clone()),
            ));
        }
        if !p.codex.is_empty() {
            let mut text = format!("Codex 接口\n{}", p.codex);
            if !p.example.is_empty() {
                text += &format!("\n示例  {}", p.example)
            }
            let enabled = self.modules.iter().any(|m| m.id == "cloud");
            items.push(Item::new(
                if enabled {
                    "查询模型并对话"
                } else {
                    "Codex 接口"
                },
                "API",
                &text,
                "部分接口仅支持 Responses。请先确认兼容 Chat Completions。只在隐藏提示下输入密钥。",
                if enabled {
                    Action::Run(Job::new("cloud").with("STARTAI_ENDPOINT", &p.codex))
                } else {
                    Action::None
                },
            ));
        }
        if !p.claude.is_empty() {
            items.push(Item::new(
                "Claude Code 接口",
                "查看",
                &p.claude,
                "在 CC Switch 中配置接口、模型与密钥。",
                Action::None,
            ));
        }
        let title = p.name.clone();
        self.push(&title, items);
    }
    fn managers(&mut self) {
        self.scan();
        let mut items = vec![];
        for tool in ["npm", "pnpm", "pip", "pip3", "scoop"] {
            if (tool == "scoop" && !cfg!(windows))
                || !self.tools.contains(&tool)
                || (tool == "pip3" && self.tools.contains(&"pip"))
            {
                continue;
            }
            items.push(Item::new(
                tool,
                "已检测",
                if tool == "scoop" {
                    "系统 Scoop · 修改核心和官方 bucket 的更新地址。软件安装包仍按各自来源下载。"
                } else {
                    "选择 MirrorZ 镜像，或恢复首次换源前的配置。"
                },
                "仅修改当前用户设置。环境变量或项目配置可能覆盖默认值。",
                Action::Manager(tool.into()),
            ));
        }
        if items.is_empty() {
            items.push(Item::new(
                "未找到可换源的工具",
                "检查环境",
                "请安装 npm、pnpm、pip 或系统 Scoop，再重启本程序。",
                "按回车查看系统环境。",
                if self.modules.iter().any(|m| m.id == "doctor") {
                    Action::Run(Job::new("doctor"))
                } else {
                    Action::None
                },
            ));
        }
        self.push("MirrorZ · 包管理器", items);
    }
    fn sources(&mut self, name: String) {
        let job = Job::new("mirrors").with("STARTAI_MANAGER", &name);
        let group = if name == "scoop" {
            "scoop"
        } else if name.starts_with("pip") {
            "pypi"
        } else {
            "npm"
        };
        let mut items: Vec<_> = self.catalog.mirrors[group]
            .iter()
            .map(|(title, url)| {
                Item::new(
                    title,
                    "MirrorZ",
                    url,
                    "确认后先检查连通性，再备份并永久换源。",
                    Action::Run(job.clone().with("STARTAI_SOURCE", url)),
                )
            })
            .collect();
        items.push(Item::new(
            "恢复原配置",
            "从备份恢复",
            "恢复首次换源前保存的用户设置。",
            "恢复成功后删除对应备份。",
            Action::Run(job.with("STARTAI_SOURCE", "restore")),
        ));
        self.push(&format!("{name} · 选择镜像"), items);
    }
    pub fn dispatch(&mut self, action: Action) -> Option<Job> {
        self.scroll = 0;
        self.status.clear();
        self.mode = Mode::Browse;
        match action {
            Action::Module(id) => match id.as_str() {
                "quick" => {
                    if !self.beginner {
                        self.toggle();
                    } else {
                        self.current().query.clear();
                        self.current().pos = 0;
                    }
                }
                "ideas" => self.push(
                    "挑一个本机示例",
                    starters().into_iter().map(|s| self.example(s)).collect(),
                ),
                "providers" | "cloud" => self.directory(id == "cloud"),
                "mirrors" => self.managers(),
                "scoop" if cfg!(windows) => {
                    let mut items = vec![Item::new(
                        "查看包状态",
                        "只读",
                        "查看各包的版本、安装状态和下载来源。",
                        "使用独立 Scoop，不修改其他软件或系统 PATH。",
                        Action::Run(Job::new("scoop").with("STARTAI_SCOOP_APP", "status")),
                    )];
                    for (id, title, desc) in [
                        (
                            "switch",
                            "CC Switch CLI",
                            "管理不同服务商的接口与模型。安装后按 1 启动。",
                        ),
                        ("codex", "Codex CLI", "安装后按 5 选择 Codex。"),
                        ("claude", "Claude Code", "安装后按 5 选择 Claude Code。"),
                        ("node", "Node.js", "为模块 6 的云端对话提供运行环境。"),
                        ("pi", "Pi", "精简工具集，按需扩展。安装后按 5 启动。"),
                        ("omp", "Oh My Pi", "内置子代理和代码导航。安装后按 5 启动。"),
                        (
                            "dsh",
                            "DeepSeek Harness",
                            "在浏览器中管理会话和插件。安装后按 5 启动。",
                        ),
                    ] {
                        items.push(Item::new(
                            title,
                            "安装 / 移除",
                            desc,
                            "首次按需安装 Scoop 核心。已安装的包输入 REMOVE 才会移除。",
                            Action::Run(Job::new("scoop").with("STARTAI_SCOOP_APP", id)),
                        ));
                    }
                    self.push("Scoop · 独立包管理", items);
                }
                "code" => self.push(
                    "编程助手",
                    assistants()
                        .into_iter()
                        .map(|a| {
                            Item::new(
                                &a.title,
                                &self.plan.tool(&a.cmd, self.tools.contains(&a.cmd.as_str())),
                                &format!("{}\n{}", a.tag, a.summary),
                                &format!("命令  {}\n{}", a.cmd, a.note),
                                Action::Run(Job::new("code").with("STARTAI_ASSISTANT", &a.cmd)),
                            )
                        })
                        .collect(),
                ),
                _ => return Some(Job::new(&id)),
            },
            Action::Toggle => self.toggle(),
            Action::Retry(job) => {
                self.pages.pop();
                return Some(job);
            }
            Action::SetMirror => {
                self.input = self.mirror.clone();
                self.mode = Mode::Mirror;
            }
            Action::Run(job) => return Some(job),
            Action::Provider(i) => self.provider(i),
            Action::Manager(name) => self.sources(name),
            Action::Custom(cloud) => {
                self.input.clear();
                self.mode = Mode::Address(cloud);
            }
            Action::Open(url) => {
                self.status = if self.preview {
                    format!("预览 · {url}")
                } else {
                    match engine::open(&url) {
                        Ok(()) => "已请求浏览器打开站点".into(),
                        Err(e) => format!("打开失败 · {e}"),
                    }
                };
            }
            _ => {}
        }
        None
    }
    pub fn key(&mut self, key: KeyEvent) -> Option<Action> {
        let k = key.code;
        if key.modifiers.contains(Mod::CONTROL) && k == K::Char('c') {
            return Some(Action::Quit);
        }
        if self.mode == Mode::Help {
            self.mode = Mode::Browse;
            return None;
        }
        if self.mode == Mode::Mirror {
            match k {
                K::Esc => {
                    self.mode = Mode::Browse;
                    self.status.clear();
                    self.input.clear();
                }
                K::Enter => {
                    if self.input.trim().is_empty() {
                        self.mirror.clear();
                        self.status = "已恢复默认下载顺序".into();
                    } else if let Some(base) = engine::mirror_url(&self.input) {
                        self.mirror = base;
                        self.status = format!("本次优先使用  {}", self.mirror);
                    } else {
                        self.status = "仅支持 HTTPS 目录，不含参数和密钥".into();
                        return None;
                    }
                    self.input.clear();
                    self.mode = Mode::Browse;
                }
                K::Backspace => {
                    self.input.pop();
                }
                K::Char(c) if c.is_ascii_graphic() && self.input.len() < 512 => self.input.push(c),
                _ => {}
            }
            return None;
        }
        if let Mode::Address(cloud) = self.mode {
            match k {
                K::Esc => {
                    self.mode = Mode::Browse;
                    self.input.clear();
                    self.status.clear();
                }
                K::Enter => {
                    if let Some(url) = engine::https(&self.input) {
                        self.input.clear();
                        self.status.clear();
                        self.mode = Mode::Browse;
                        let action = if cloud {
                            Action::Run(Job::new("cloud").with("STARTAI_ENDPOINT", &url))
                        } else {
                            Action::Open(url.clone())
                        };
                        self.push(
                            "核对目标地址",
                            vec![Item::new(
                                if cloud {
                                    "使用此接口"
                                } else {
                                    "用浏览器打开"
                                },
                                "HTTPS",
                                &url,
                                "请核对完整域名，回车继续，Esc 取消。",
                                action,
                            )],
                        );
                    } else {
                        self.status = "地址无效 · 仅限 HTTPS 域名及路径".into();
                    }
                }
                K::Backspace => {
                    self.input.pop();
                }
                K::Char(c) if !c.is_control() && self.input.len() < 512 => self.input.push(c),
                _ => {}
            }
            return None;
        }
        if self.mode == Mode::Search {
            match k {
                K::Esc => {
                    self.current().query.clear();
                    self.current().pos = 0;
                    self.mode = Mode::Browse;
                }
                K::Enter => {
                    self.mode = Mode::Browse;
                    return self.selected();
                }
                K::Up => self.shift(-1),
                K::Down => self.shift(1),
                K::Backspace => {
                    self.current().query.pop();
                    self.current().pos = 0;
                }
                K::Char(c) if !c.is_control() && self.page().query.len() < 100 => {
                    self.current().query.push(c);
                    self.current().pos = 0;
                }
                _ => {}
            }
            self.scroll = 0;
            return None;
        }
        self.status.clear();
        match k {
            K::Char('q' | 'Q') => return Some(Action::Quit),
            K::Esc | K::Backspace | K::Left => {
                self.scroll = 0;
                if !self.page().query.is_empty() {
                    self.current().query.clear();
                    self.current().pos = 0;
                } else if self.pages.len() > 1 {
                    self.pages.pop();
                } else if k == K::Esc {
                    return Some(Action::Quit);
                }
            }
            K::Down | K::Char('j') => self.shift(1),
            K::Up | K::Char('k') => self.shift(-1),
            K::Home => {
                self.current().pos = 0;
                self.scroll = 0;
            }
            K::End => {
                self.current().pos = self.page().visible().len().saturating_sub(1);
                self.scroll = 0;
            }
            K::PageDown => self.scroll = self.scroll.saturating_add(2),
            K::PageUp => self.scroll = self.scroll.saturating_sub(2),
            K::Enter | K::Right => return self.selected(),
            K::Char('m' | 'M') => {
                self.input = self.mirror.clone();
                self.mode = Mode::Mirror;
            }
            K::Tab if self.pages.len() == 1 => return Some(Action::Toggle),
            K::Char('/') => {
                if self.pages.len() == 1 && self.beginner {
                    self.toggle();
                }
                self.mode = Mode::Search;
            }
            K::Char('?') | K::F(1) => self.mode = Mode::Help,
            K::Char(c) if c.is_ascii_alphabetic() && self.pages.len() == 1 => {
                if let Some(m) = self
                    .modules
                    .iter()
                    .find(|m| m.shortcut == Some(c.to_ascii_uppercase()))
                {
                    return Some(Action::Module(m.id.clone()));
                }
            }
            K::Char('1'..='9') if self.pages.len() == 1 && !self.beginner => {
                if let K::Char(c) = k {
                    self.current().query.clear();
                    let idx = c.to_digit(10).unwrap() as usize - 1;
                    if let Some(m) = self.modules.get(idx) {
                        let id = m.id.clone();
                        if let Some(pos) = self
                            .page()
                            .items
                            .iter()
                            .position(|i| matches!(&i.action,Action::Module(name) if name==&id))
                        {
                            self.current().pos = pos;
                        }
                        return Some(Action::Module(id));
                    }
                }
            }
            _ => {}
        }
        None
    }
}

use std::{
    env, fs, io,
    process::{Command, ExitStatus},
};
use tempfile::Builder;

#[cfg(windows)]
const PROGRAM: &[u8] = include_bytes!("../../site/start.ps1");
#[cfg(not(windows))]
const PROGRAM: &[u8] = include_bytes!("../../site/start.sh");

#[derive(Clone, Debug)]
pub struct Job {
    pub id: String,
    pub options: Vec<(&'static str, String)>,
}
impl Job {
    pub fn new(id: &str) -> Self {
        Self {
            id: id.into(),
            options: vec![],
        }
    }
    pub fn with(mut self, k: &'static str, v: &str) -> Self {
        self.options.push((k, v.into()));
        self
    }
}

#[cfg(windows)]
fn powershell() -> Command {
    let path =
        std::path::PathBuf::from(env::var_os("SystemRoot").unwrap_or_else(|| r"C:\Windows".into()))
            .join(r"System32\WindowsPowerShell\v1.0\powershell.exe");
    let mut cmd = Command::new(path);
    cmd.args(["-NoLogo", "-NoProfile"]);
    cmd
}

pub fn run(job: &Job, preview: bool) -> io::Result<ExitStatus> {
    let mut file = Builder::new()
        .prefix("startAI-")
        .suffix(if cfg!(windows) { ".ps1" } else { ".sh" })
        .tempfile()?;
    use io::Write;
    file.write_all(PROGRAM)?;
    let path = file.into_temp_path();
    #[cfg(windows)]
    let mut cmd = powershell();
    #[cfg(windows)]
    cmd.args(["-ExecutionPolicy", "RemoteSigned", "-File"]);
    #[cfg(not(windows))]
    let mut cmd = Command::new("bash");
    for key in [
        "STARTAI_STARTER",
        "STARTAI_ASSISTANT",
        "STARTAI_ENDPOINT",
        "STARTAI_SCOOP_APP",
        "STARTAI_MANAGER",
        "STARTAI_SOURCE",
    ] {
        cmd.env_remove(key);
    }
    for (key, value) in &job.options {
        cmd.env(key, value);
    }
    if env::var_os("STARTAI_CACHE").is_none() {
        if let Some(cache) = env::current_exe()
            .ok()
            .and_then(|p| p.parent().map(|d| d.join("cache")))
            .filter(|d| d.is_dir())
        {
            cmd.env("STARTAI_CACHE", cache);
            if matches!(job.id.as_str(), "local" | "ideas") && adjacent_cache().is_some() {
                cmd.env("STARTAI_OFFLINE", "1");
            }
        }
    }
    cmd.arg(&path)
        .env("STARTAI_RUN", &job.id)
        .env("STARTAI_PREVIEW", if preview { "1" } else { "0" })
        .status()
}

pub fn adjacent_cache() -> Option<std::path::PathBuf> {
    let cache = env::current_exe().ok()?.parent()?.join("cache");
    let rows: Vec<serde_json::Value> =
        serde_json::from_str(include_str!("../../tools.lock.json")).ok()?;
    let os = match env::consts::OS {
        "windows" => "win",
        "macos" => "darwin",
        _ => "linux",
    };
    let arch = match env::consts::ARCH {
        "aarch64" => "arm64",
        "x86_64" => "x64",
        _ => return None,
    };
    let platform = format!("{os}-{arch}");
    for tool in ["llama", "qwen"] {
        let row = rows
            .iter()
            .find(|r| r["tool"] == tool && (r["platform"] == platform || r["platform"] == "all"))?;
        if !cache
            .join(row["url"].as_str()?.rsplit('/').next()?)
            .is_file()
        {
            return None;
        }
    }
    Some(cache)
}

pub fn present(name: &str) -> bool {
    let extensions: &[&str] = if cfg!(windows) {
        &[".exe", ".cmd"]
    } else {
        &[""]
    };
    env::split_paths(&env::var_os("PATH").unwrap_or_default())
        .filter(|p| p.is_absolute())
        .any(|p| {
            extensions.iter().any(|ext| {
                let Ok(meta) = fs::metadata(p.join(format!("{name}{ext}"))) else {
                    return false;
                };
                #[cfg(unix)]
                {
                    use std::os::unix::fs::PermissionsExt;
                    if meta.permissions().mode() & 0o111 == 0 {
                        return false;
                    }
                }
                meta.is_file()
            })
        })
}

// Allow only public-style DNS names with an optional port and a plain path.
// No login data, query, shell syntax or fragments pass through this boundary.
pub fn https(input: &str) -> Option<String> {
    let raw = input.trim();
    let raw = raw.strip_prefix("https://").unwrap_or(raw);
    let (host, path) = raw.split_once('/').unwrap_or((raw, ""));
    let domain = if let Some((name, port)) = host.split_once(':') {
        if !port.bytes().all(|c| c.is_ascii_digit()) || port.parse::<u16>().ok()? == 0 {
            return None;
        }
        name
    } else {
        host
    };
    let (_, tld) = domain.rsplit_once('.')?;
    if raw.len() > 512
        || domain.len() > 253
        || tld.len() < 2
        || !tld.bytes().all(|c| c.is_ascii_alphabetic())
        || domain.split('.').any(|s| {
            s.is_empty()
                || s.len() > 63
                || s.starts_with('-')
                || s.ends_with('-')
                || !s.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'-')
        })
        || !path
            .bytes()
            .all(|c| c.is_ascii_alphanumeric() || b"/._~-".contains(&c))
    {
        return None;
    }
    Some(format!("https://{raw}"))
}

pub fn open(url: &str) -> io::Result<()> {
    let url = https(url).ok_or_else(|| io::Error::other("无效的 HTTPS 地址"))?;
    #[cfg(windows)]
    let status = powershell()
        .env("STARTAI_PAGE", url)
        .args([
            "-NonInteractive",
            "-Command",
            "Start-Process -FilePath $env:STARTAI_PAGE -ErrorAction Stop",
        ])
        .output()?
        .status;
    #[cfg(not(windows))]
    let status = Command::new(if cfg!(target_os = "macos") {
        "open"
    } else {
        "xdg-open"
    })
    .arg(url)
    .output()?
    .status;
    if status.success() {
        Ok(())
    } else {
        Err(io::Error::other("请手动打开上方网址"))
    }
}

pub fn mirror_url(input: &str) -> Option<String> {
    let url = https(input)?;
    let base = url.trim_end_matches('/');
    let domain = base[8..].split('/').next()?.to_ascii_lowercase();
    if base[8..].contains(':')
        || base[8..].contains("//")
        || base.contains("..")
        || [
            "github.com",
            "githubusercontent.com",
            "githubassets.com",
            "github.io",
            "githubapp.com",
        ]
        .iter()
        .any(|d| domain == *d || domain.ends_with(&format!(".{d}")))
    {
        return None;
    }
    Some(base.to_string())
}

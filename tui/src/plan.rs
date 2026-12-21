//! Read-only estimates. Installation still verifies every archive in the script.
use serde::Deserialize;
use std::{
    collections::HashMap,
    env, fs,
    path::{Component, Path, PathBuf},
};

#[derive(Deserialize)]
struct Asset {
    tool: String,
    platform: String,
    version: String,
    mb: u64,
    url: String,
    digest: String,
    previous_digest: Option<String>,
}
#[derive(Default)]
pub struct Plan {
    states: HashMap<String, State>,
    pub installed: bool,
    pub cached: bool,
    pub download: u64,
    pub required: u64,
    pub free: Option<u64>,
    pub ram: Option<u64>,
    pub issue: Option<String>,
}
#[derive(Clone, Copy)]
enum State {
    Ready,
    Cached(u64),
    Missing(u64),
    Broken,
}
fn root() -> Option<PathBuf> {
    #[cfg(windows)]
    let dir = env::var_os("LOCALAPPDATA").map(PathBuf::from)?;
    #[cfg(not(windows))]
    let dir = env::var_os("XDG_DATA_HOME")
        .map(PathBuf::from)
        .or_else(|| env::var_os("HOME").map(|p| PathBuf::from(p).join(".local/share")))?;
    Some(dir.join("startAIonetap"))
}
#[cfg(windows)]
fn resources(dir: &Path) -> (Option<u64>, Option<u64>) {
    use std::os::windows::ffi::OsStrExt;
    use windows_sys::Win32::{
        Storage::FileSystem::GetDiskFreeSpaceExW,
        System::SystemInformation::{GlobalMemoryStatusEx, MEMORYSTATUSEX},
    };
    let mut info = MEMORYSTATUSEX {
        dwLength: std::mem::size_of::<MEMORYSTATUSEX>() as u32,
        ..Default::default()
    };
    let mut free = 0;
    let disk = dir.ancestors().find(|p| p.is_dir()).and_then(|p| {
        let wide: Vec<u16> = p.as_os_str().encode_wide().chain(Some(0)).collect();
        // SAFETY: the NUL-terminated input and writable output live until the call returns.
        let ok = unsafe {
            GetDiskFreeSpaceExW(
                wide.as_ptr(),
                &mut free,
                std::ptr::null_mut(),
                std::ptr::null_mut(),
            )
        };
        (ok != 0).then_some(free >> 20)
    });
    // SAFETY: dwLength matches the memory structure and info is writable.
    let ok = unsafe { GlobalMemoryStatusEx(&mut info) };
    (disk, (ok != 0).then_some(info.ullTotalPhys >> 20))
}
#[cfg(not(windows))]
fn resources(_: &Path) -> (Option<u64>, Option<u64>) {
    (None, None)
}
fn valid(dir: &Path, a: &Asset) -> bool {
    let Ok(s) = fs::read_to_string(dir.join(".startai")) else {
        return false;
    };
    let mut lines = s.lines();
    let (Some(hash), Some(rel), None) = (lines.next(), lines.next(), lines.next()) else {
        return false;
    };
    let name = match a.tool.as_str() {
        "llama" => "llama-cli",
        "qwen" => "model.gguf",
        "switch" => "cc-switch",
        "dsh" if cfg!(windows) => "deepseek-harness-sdk-runtime-win-x64",
        id => id,
    };
    let file = if cfg!(windows) && a.tool != "qwen" {
        format!("{name}.exe")
    } else {
        name.to_string()
    };
    (hash.eq_ignore_ascii_case(&a.digest)
        || a.previous_digest
            .as_ref()
            .is_some_and(|d| hash.eq_ignore_ascii_case(d)))
        && Path::new(rel)
            .components()
            .all(|c| matches!(c, Component::Normal(_)))
        && Path::new(rel).file_name() == Some(file.as_ref())
        && dir.join(rel).is_file()
}
impl Plan {
    pub fn scan(tar: bool) -> Self {
        let os = match env::consts::OS {
            "windows" => "win",
            "macos" => "darwin",
            _ => "linux",
        };
        let cpu = if cfg!(windows)
            && ["PROCESSOR_ARCHITEW6432", "PROCESSOR_ARCHITECTURE"]
                .iter()
                .any(|k| env::var(k).is_ok_and(|v| v.eq_ignore_ascii_case("ARM64")))
        {
            "arm64"
        } else {
            match env::consts::ARCH {
                "aarch64" => "arm64",
                "x86_64" => "x64",
                _ => "other",
            }
        };
        let cache = env::var_os("STARTAI_CACHE")
            .map(PathBuf::from)
            .or_else(|| Some(env::current_exe().ok()?.parent()?.join("cache")));
        let Some(dir) = root() else {
            return Self {
                issue: Some("未找到用户数据目录".into()),
                ..Self::default()
            };
        };
        let mut p = Self::inspect(
            &dir,
            cache.as_deref(),
            &format!("{os}-{cpu}"),
            tar,
            env::var("STARTAI_OFFLINE").as_deref() == Ok("1"),
        );
        (p.free, p.ram) = resources(&dir);
        if p.free.is_some_and(|mb| mb < p.required) {
            p.issue = Some("安装盘空间不足，可先按 8 清理组件".into());
        }
        p
    }
    fn inspect(
        root: &Path,
        cache: Option<&Path>,
        platform: &str,
        tar: bool,
        offline: bool,
    ) -> Self {
        let mut p = Self::default();
        let rows: Vec<Asset> = serde_json::from_str(include_str!("../../tools.lock.json")).unwrap();
        for a in rows
            .into_iter()
            .filter(|a| a.platform == "all" || a.platform == platform)
        {
            let dir = root
                .join("tools")
                .join(format!("{}-{}-{}", a.tool, a.version, a.platform));
            let scoop = root
                .join("scoop/apps")
                .join(format!("startai-{}", a.tool))
                .join(&a.version);
            let archive = a.url.rsplit('/').next().unwrap();
            let state = if valid(&dir, &a)
                || (platform.starts_with("win-")
                    && !matches!(a.tool.as_str(), "llama" | "qwen")
                    && valid(&scoop, &a))
            {
                State::Ready
            } else if dir.exists() {
                State::Broken
            } else if cache.is_some_and(|d| d.join(archive).is_file()) {
                State::Cached(a.mb)
            } else {
                State::Missing(a.mb)
            };
            p.states.insert(a.tool, state);
        }
        let mut size = 0;
        for id in ["llama", "qwen"] {
            match p.states.get(id) {
                Some(State::Ready) => continue,
                None => p.issue = Some("当前平台缺少本机模型组件".into()),
                Some(State::Broken) => p.issue = Some(format!("{id} 目录不完整，按 7 检查")),
                Some(State::Missing(mb)) => {
                    size += mb;
                    p.download += mb;
                    if offline {
                        p.issue = Some(format!("离线包缺少 {id}，请完整解压"));
                    }
                }
                Some(State::Cached(mb)) => size += mb,
            }
            if id == "llama" && !tar && p.issue.is_none() {
                p.issue = Some("缺少 tar 解压工具，按 7 检查".into());
            }
        }
        p.required = if size > 0 { 3 * size + 100 } else { 0 };
        p.installed = size == 0 && p.issue.is_none();
        p.cached = size > 0 && p.download == 0 && p.issue.is_none();
        p
    }
    pub fn badge(&self) -> String {
        if self.issue.is_some() {
            "需要检查".into()
        } else if self.installed {
            "已就绪".into()
        } else if self.cached {
            "离线包待校验".into()
        } else {
            format!("约 {} MB", self.download)
        }
    }
    pub fn details(&self) -> String {
        let mut text = if self.installed {
            "本机组件已安装，直接开始。".into()
        } else if self.cached {
            "已找到离线文件，将先校验再安装。".into()
        } else if self.download > 0 {
            format!("还需下载约 {} MB，确认后才安装。", self.download)
        } else {
            String::new()
        };
        if self.required > 0 {
            text += &format!("\n预留 {:.1} GiB", self.required as f64 / 1024.);
            if let Some(m) = self.free {
                text += &format!("  ·  可用 {:.1} GiB", m as f64 / 1024.);
            }
        }
        if let Some(m) = self.ram {
            text += &format!("\n内存 {:.1} GiB", m as f64 / 1024.);
            text += if m < 3584 {
                "  ·  偏低，建议选云端"
            } else {
                "  ·  建议 4 GiB 以上"
            };
        }
        if let Some(err) = &self.issue {
            text += &format!("\n请注意  {err}");
        }
        text
    }
    pub fn tool(&self, id: &str, system: bool) -> String {
        match self.states.get(id) {
            Some(State::Ready) => "已安装 · 可复用".into(),
            _ if system => "检测到系统命令，启动时复核".into(),
            Some(State::Broken) => "安装目录需检查".into(),
            Some(State::Cached(_)) => "本地缓存待校验".into(),
            Some(State::Missing(mb)) => format!("首次下载约 {mb} MB"),
            None => "此平台暂无安装包".into(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn partial_offline_and_installed() {
        let tmp = tempfile::tempdir().unwrap();
        let root = tmp.path();
        let scan = |offline| Plan::inspect(root, Some(root), "win-x64", true, offline);
        assert_eq!(scan(false).download, 668);
        assert!(scan(true).issue.is_some());
        let rows: Vec<Asset> = serde_json::from_str(include_str!("../../tools.lock.json")).unwrap();
        for id in ["qwen", "llama"] {
            let a = rows
                .iter()
                .find(|r| r.tool == id && matches!(r.platform.as_str(), "all" | "win-x64"))
                .unwrap();
            fs::write(root.join(a.url.rsplit('/').next().unwrap()), "cache").unwrap();
            if id == "qwen" {
                assert_eq!(scan(false).download, 28);
            } else {
                assert!(scan(true).cached);
            }
        }
        for a in rows.iter().filter(|a| {
            matches!(a.tool.as_str(), "llama" | "qwen")
                && matches!(a.platform.as_str(), "all" | "win-x64")
        }) {
            let dir = root
                .join("tools")
                .join(format!("{}-{}-{}", a.tool, a.version, a.platform));
            fs::create_dir_all(&dir).unwrap();
            assert!(scan(false).issue.is_some());
            let name = if a.tool == "qwen" {
                "model.gguf"
            } else if cfg!(windows) {
                "llama-cli.exe"
            } else {
                "llama-cli"
            };
            fs::write(dir.join(name), "file").unwrap();
            fs::write(dir.join(".startai"), format!("{}\n{name}\n", a.digest)).unwrap();
        }
        assert!(scan(true).installed);
        assert_eq!(scan(true).required, 0);
    }
}

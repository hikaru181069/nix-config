//! Optional Neovim foreground colors for fenced chat code blocks.

use ratatui::text::{Line, Span};
use std::collections::VecDeque;
use std::process::{Child, Command, Stdio};
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, Instant};

use crate::terminal_palette::best_color;

const STARTUP_TIMEOUT: Duration = Duration::from_millis(650);
const REQUEST_TIMEOUT: Duration = Duration::from_millis(300);
const MAX_CODE_BYTES: usize = 32 * 1024;
const MAX_RESPONSE_BYTES: u64 = 1024 * 1024;
type Ranges = Vec<Vec<(usize, usize, u32)>>;

struct Highlighter {
    server: Child,
    directory: tempfile::TempDir,
    cache: VecDeque<(String, String, Option<Ranges>)>,
}

impl Highlighter {
    fn start() -> Option<Self> {
        // macOS limits Unix socket paths to about 100 bytes.
        let directory = tempfile::Builder::new()
            .prefix("codex-nvim-")
            .tempdir_in("/tmp")
            .ok()?;
        let script = directory.path().join("highlight.lua");
        std::fs::write(&script, include_str!("neovim-highlight.lua")).ok()?;
        let mut server = Command::new("nvim")
            .current_dir(directory.path())
            .args(["--headless", "--listen"])
            .arg(directory.path().join("rpc.sock"))
            .args(["-i", "NONE", "--cmd", "set nomodeline noexrc"])
            .arg(format!("+luafile {}", script.display()))
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .ok()?;
        let deadline = Instant::now() + STARTUP_TIMEOUT;
        while !directory.path().join("ready").exists() && Instant::now() < deadline {
            if server.try_wait().ok()?.is_some() {
                return None;
            }
            std::thread::sleep(Duration::from_millis(5));
        }
        Some(Self {
            server,
            directory,
            cache: VecDeque::new(),
        })
    }

    fn request(&mut self, code: &str, language: &str) -> Option<&Ranges> {
        if let Some(index) = self
            .cache
            .iter()
            .position(|(cached_code, lang, _)| cached_code == code && lang == language)
        {
            return self.cache.get(index)?.2.as_ref();
        }
        let ranges = self.query(code, language)?;
        if self.cache.len() == 16 {
            self.cache.pop_front();
        }
        self.cache
            .push_back((code.to_owned(), language.to_owned(), ranges));
        self.cache.back()?.2.as_ref()
    }

    fn query(&mut self, code: &str, language: &str) -> Option<Option<Ranges>> {
        let directory = self.directory.path();
        if self.server.try_wait().ok()?.is_some() || !directory.join("ready").exists() {
            return None;
        }
        let request = serde_json::json!({ "code": code, "language": language });
        std::fs::write(directory.join("request.json"), request.to_string()).ok()?;
        let output = tempfile::tempfile_in(directory).ok()?;
        let mut client = Command::new("nvim")
            .current_dir(directory)
            .arg("--server")
            .arg(directory.join("rpc.sock"))
            .args(["--remote-expr", "luaeval('codex_highlight()')"])
            .stdin(Stdio::null())
            .stdout(output.try_clone().ok()?)
            .stderr(Stdio::null())
            .spawn()
            .ok()?;
        let deadline = Instant::now() + REQUEST_TIMEOUT;
        loop {
            match client.try_wait() {
                Ok(Some(status)) if status.success() => break,
                Ok(Some(_)) => return None,
                Ok(None) if Instant::now() < deadline => {
                    std::thread::sleep(Duration::from_millis(2))
                }
                _ => {
                    let _ = client.kill();
                    let _ = client.wait();
                    let _ = self.server.kill();
                    let _ = self.server.wait();
                    let _ = std::fs::remove_dir_all(directory);
                    return None;
                }
            }
        }
        if output.metadata().ok()?.len() > MAX_RESPONSE_BYTES {
            return None;
        }
        use std::io::{Seek, SeekFrom};
        let mut output = output;
        output.seek(SeekFrom::Start(0)).ok()?;
        serde_json::from_reader(output).ok()
    }
}

pub(super) fn highlight(code: &str, language: &str) -> Option<Vec<Line<'static>>> {
    if cfg!(test)
        || !cfg!(unix)
        || code.len() > MAX_CODE_BYTES
        || code.is_empty()
        || language.is_empty()
    {
        return None;
    }
    static SERVER: OnceLock<Option<Mutex<Highlighter>>> = OnceLock::new();
    let mut server = SERVER
        .get_or_init(|| Highlighter::start().map(Mutex::new))
        .as_ref()?
        .try_lock()
        .ok()?;
    let lines = server.request(code, language)?;
    if lines.len() != code.lines().count() {
        return None;
    }
    lines
        .iter()
        .zip(code.lines())
        .map(|(ranges, source)| {
            let mut spans = Vec::new();
            let mut cursor = 0;
            for &(start, end, rgb) in ranges {
                if start < cursor || start >= end || rgb > 0xffffff {
                    return None;
                }
                if cursor < start {
                    spans.push(Span::raw(source.get(cursor..start)?.to_owned()));
                }
                let [_, red, green, blue] = rgb.to_be_bytes();
                spans.push(Span::styled(
                    source.get(start..end)?.to_owned(),
                    ratatui::style::Style::default().fg(best_color((red, green, blue))),
                ));
                cursor = end;
            }
            if cursor < source.len() {
                spans.push(Span::raw(source.get(cursor..)?.to_owned()));
            }
            Some(Line::from(spans))
        })
        .collect()
}

//! Neovim のステータスラインと同じ見た目で、Codex のステータスラインを組み立てる（nix-config の書きかえ）
//!
//! 色は ~/.codex/themes/nix-config-statusline（nvim/lua/claude_theme.lua が Neovim のパレットから書き出す）から読む。
//! ファイルが無い・読めない・色の数が少ない端末では None を返し、Codex の元の描き方に戻る。
//!
//! 形（Neovim の nvim/lua/statusline.lua と同じ）
//!   左端: 1つ目の項目をかたまりにする（地 block、文字 bar、太字）。そのあとに同じ色の三角（）か斜め（◣）
//!   残り: 文字 text の項目を、細い区切り（か ＼。色 sep）でつなぐ
//!   区切りの記号は、色のファイルの right・right_thin の行（bar コマンドで選んだ形。無ければ三角）
//!   行全体の地は bar（tmux のバーと同じ色）

use std::collections::HashMap;
use std::sync::OnceLock;

use ratatui::style::Color;
use ratatui::style::Modifier;
use ratatui::style::Style;
use ratatui::text::Span;

use super::status_line_setup::StatusLineItem;
use crate::terminal_hyperlinks::HyperlinkLine;
use crate::terminal_palette::StdoutColorLevel;
use crate::terminal_palette::effective_stdout_color_level;

const RIGHT: &str = "\u{e0b0}";
const RIGHT_THIN: &str = "\u{e0b1}";

pub(crate) struct Colors {
    pub(crate) bar: Color,
    block: Color,
    text: Color,
    sep: Color,
    right: String,
    right_thin: String,
}

fn parse_hex(hex: &str) -> Option<Color> {
    let hex = hex.trim().trim_start_matches('#');
    if hex.len() != 6 {
        return None;
    }
    let byte = |i: usize| u8::from_str_radix(hex.get(i..i + 2)?, 16).ok();
    Some(Color::Rgb(byte(0)?, byte(2)?, byte(4)?))
}

/// 色のファイルを起動のときに1回だけ読む。「名前 #rrggbb」を1行ずつ
pub(crate) fn colors() -> Option<&'static Colors> {
    static COLORS: OnceLock<Option<Colors>> = OnceLock::new();
    COLORS
        .get_or_init(|| {
            if effective_stdout_color_level() != StdoutColorLevel::TrueColor {
                return None;
            }
            let home = std::env::var_os("HOME")?;
            let path = std::path::Path::new(&home).join(".codex/themes/nix-config-statusline");
            let text = std::fs::read_to_string(path).ok()?;
            let map: HashMap<&str, Color> = text
                .lines()
                .filter_map(|line| {
                    let (name, hex) = line.split_once(char::is_whitespace)?;
                    Some((name, parse_hex(hex)?))
                })
                .collect();
            // 区切りの記号（「right 記号」の行）。無ければ三角
            let glyph = |key: &str, default: &str| {
                text.lines()
                    .find_map(|line| {
                        let (name, value) = line.split_once(char::is_whitespace)?;
                        (name == key).then(|| value.trim().to_string())
                    })
                    .filter(|value| !value.is_empty())
                    .unwrap_or_else(|| default.to_string())
            };
            Some(Colors {
                bar: *map.get("bar")?,
                block: *map.get("block")?,
                text: *map.get("text")?,
                sep: *map.get("sep")?,
                right: glyph("right", RIGHT),
                right_thin: glyph("right_thin", RIGHT_THIN),
            })
        })
        .as_ref()
}

/// Neovim と同じ形のステータスラインを作る。色のファイルが無ければ None（Codex の元の描き方を使う）
pub(crate) fn build(
    segments: &[(StatusLineItem, String)],
    pull_request_url: Option<&str>,
) -> Option<HyperlinkLine> {
    let c = colors()?;
    let mut segments = segments
        .iter()
        .map(|(item, text)| {
            let text: String = text.chars().filter(|ch| !ch.is_control()).collect();
            (*item, text)
        })
        .filter(|(_, text)| !text.trim().is_empty());
    let (_, first) = segments.next()?;
    let bar = Style::default().bg(c.bar);
    let mut line = HyperlinkLine::default();
    line.line.style = bar;
    line.line.push_span(Span::styled(
        format!(" {first} "),
        Style::default()
            .fg(c.bar)
            .bg(c.block)
            .add_modifier(Modifier::BOLD),
    ));
    line.line
        .push_span(Span::styled(c.right.as_str(), Style::default().fg(c.block).bg(c.bar)));
    for (index, (item, text)) in segments.enumerate() {
        if index > 0 {
            line.line
                .push_span(Span::styled(c.right_thin.as_str(), Style::default().fg(c.sep).bg(c.bar)));
        }
        let style = Style::default().fg(c.text).bg(c.bar);
        if item == StatusLineItem::PullRequestNumber {
            line.line.push_span(Span::styled(" ", style));
            line.push_span(Span::styled(text, style.underlined()), pull_request_url);
            line.line.push_span(Span::styled(" ", style));
        } else {
            line.line.push_span(Span::styled(format!(" {text} "), style));
        }
    }
    Some(line)
}

/// tmux のバーと同じ縮め方: 左端のかたまりと三角は残し、その右の並びが入りきらないときは、
/// 並びの左側を切って「<」を出す。Neovim の見た目でないとき・かたまりだけで入りきらないときは None（元の「…」で切る）
pub(crate) fn truncate_left(
    line: &ratatui::text::Line<'static>,
    width: usize,
) -> Option<ratatui::text::Line<'static>> {
    use crate::width::display_width;
    let c = colors()?;
    if line.spans.len() < 3 {
        return None;
    }
    let (head, rest) = line.spans.split_at(2);
    let head_width: usize = head.iter().map(|span| display_width(&span.content)).sum();
    // 「<」の1文字ぶんを引いた、並びに使える幅
    let available = width.checked_sub(head_width + 1)?;
    let mut rest: Vec<Span<'static>> = rest.to_vec();
    let mut total: usize = rest.iter().map(|span| display_width(&span.content)).sum();
    while total > available && !rest.is_empty() {
        let first = &mut rest[0];
        let mut chars = first.content.chars();
        match chars.next() {
            Some(ch) => {
                total -= display_width(ch.encode_utf8(&mut [0; 4]));
                first.content = chars.as_str().to_owned().into();
            }
            None => {}
        }
        if rest[0].content.is_empty() {
            rest.remove(0);
        }
    }
    let mut spans = head.to_vec();
    spans.push(Span::styled("<", Style::default().fg(c.text).bg(c.bar)));
    spans.extend(rest);
    Some(ratatui::text::Line::from(spans).style(line.style))
}

/// ふだんの画面のステータスラインを覚えておく（記録の画面でも同じものを出すため）
static LAST: std::sync::Mutex<Option<ratatui::text::Line<'static>>> = std::sync::Mutex::new(None);

pub(crate) fn remember(line: &ratatui::text::Line<'static>) {
    if colors().is_some()
        && let Ok(mut last) = LAST.lock()
    {
        *last = Some(line.clone());
    }
}

/// 記録の画面で、いちばん下の1行をステータスラインのために空ける。（残りの場所, ステータスラインの行）を返す
pub(crate) fn split_status_row(area: ratatui::layout::Rect) -> (ratatui::layout::Rect, Option<ratatui::layout::Rect>) {
    let has_line = LAST.lock().map(|last| last.is_some()).unwrap_or(false);
    if colors().is_none() || !has_line || area.height < 4 {
        return (area, None);
    }
    let rest = ratatui::layout::Rect { height: area.height - 1, ..area };
    let row = ratatui::layout::Rect { y: area.bottom() - 1, height: 1, ..area };
    (rest, Some(row))
}

/// 覚えておいたステータスラインを、記録の画面のいちばん下の行に描く
pub(crate) fn render_remembered(row: ratatui::layout::Rect, buf: &mut ratatui::buffer::Buffer) {
    use ratatui::widgets::Widget;
    let Some(c) = colors() else { return };
    let Some(line) = LAST.lock().ok().and_then(|last| last.clone()) else { return };
    let width = usize::from(row.width);
    let line = if line.width() > width {
        truncate_left(&line, width).unwrap_or(line)
    } else {
        line
    };
    buf.set_style(row, Style::default().bg(c.bar));
    line.render(row, buf);
}

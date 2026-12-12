-- Claude Code の色（~/.claude/themes/nix.json）と Codex の入力欄の色を、今の Neovim の色から作る
-- theme コマンドがテーマを切りかえたあとに、nvim --headless で呼ぶ（Claude Code はファイルが変わるとすぐ読み直す）
-- 割り当ては Neovim の役割どおり: 文字 Normal、薄い文字 Comment、枠 FloatBorder、目立たせる色 Title、診断の色、差分 DiffAdd/DiffDelete
local M = {}

local function color(group, key)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  local v = hl[key]
  return v and string.format("#%06x", v) or nil
end

function M.write(path)
  path = path or vim.fn.expand("~/.claude/themes/nix.json")
  local p = require("palette")
  local fg = color("Normal", "fg") or p.fg
  local bright = color("Search", "fg") or p.fg_bright
  local accent = color("Title", "fg") or p.blue
  local overrides = {
    text = fg,
    inverseText = color("Normal", "bg") or p.bg,
    inactive = color("Comment", "fg"),
    inactiveShimmer = fg,
    subtle = color("LineNr", "fg"),
    claude = accent,
    claudeShimmer = bright,
    suggestion = accent,
    permission = accent,
    permissionShimmer = bright,
    remember = color("Keyword", "fg"),
    success = color("DiagnosticOk", "fg"),
    error = color("DiagnosticError", "fg"),
    warning = color("DiagnosticWarn", "fg"),
    warningShimmer = bright,
    merged = color("Keyword", "fg"),
    promptBorder = color("FloatBorder", "fg"),
    promptBorderShimmer = color("Comment", "fg"),
    planMode = color("Special", "fg"),
    autoAccept = color("Keyword", "fg"),
    bashBorder = color("String", "fg"),
    ide = color("DiagnosticInfo", "fg"),
    fastMode = color("DiagnosticWarn", "fg"),
    fastModeShimmer = bright,
    diffAdded = color("DiffAdd", "bg"),
    diffRemoved = color("DiffDelete", "bg"),
    diffAddedDimmed = color("CursorLine", "bg"),
    diffRemovedDimmed = color("CursorLine", "bg"),
    diffAddedWord = p.diff_add_emph,
    diffRemovedWord = p.diff_delete_emph,
    -- 説明に載っていない色。名前は background だが、背景ではなく「裏で動いている作業」（「2 shells」など）の文字の色。
    -- 標準は青緑で、目立たせるための色なので、Neovim の Special にする
    background = color("Special", "fg"),
    userMessageBackground = color("CursorLine", "bg"),
    userMessageBackgroundHover = color("CursorLine", "bg"),
    bashMessageBackgroundColor = color("CursorLine", "bg"),
    memoryBackgroundColor = color("CursorLine", "bg"),
    selectionBg = color("Visual", "bg"),
    composerSidebarBackground = color("NormalFloat", "bg"),
    rate_limit_fill = accent,
    rate_limit_empty = color("LineNr", "fg"),
    briefLabelYou = color("Comment", "fg"),
    briefLabelClaude = accent,
  }
  -- 土台は dark-ansi: Claude Code はコードの色分けの色をテーマで決められず、dark だとどのテーマでも Monokai の固定の色になる。
  -- dark-ansi だとターミナルの16色（＝そのテーマの色）を使うので、Neovim の色に近くなる（役の割り当ては Claude Code の決まりのまま）
  -- 明るいテーマ（catppuccin-latte など）は light-ansi
  local base = vim.o.background == "light" and "light-ansi" or "dark-ansi"
  local theme = { name = "Neovim (" .. (vim.g.colors_name or "?") .. ")", base = base, overrides = overrides }
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  -- 書きかけのファイルを Claude Code が読まないように、別の名前に書いてから入れかえる
  local tmp = path .. ".tmp"
  vim.fn.writefile({ vim.json.encode(theme) }, tmp)
  os.rename(tmp, path)
  -- Codex の入力欄と送信済みの発言の色（「文字の色 背景の色」）。Claude Code の自分のメッセージの帯と同じ色にする
  -- （flake.nix で書きかえた Codex が、起動のときにこのファイルを読む）
  local codex = vim.fn.expand("~/.codex/themes/nix-config-prompt")
  vim.fn.mkdir(vim.fn.fnamemodify(codex, ":h"), "p")
  vim.fn.writefile({ overrides.text .. " " .. overrides.userMessageBackground }, codex .. ".tmp")
  os.rename(codex .. ".tmp", codex)
  -- Codex のステータスラインの色（flake.nix で書きかえた Codex が読む。codex/nix_statusline.rs）
  -- Neovim のステータスライン（nvim/lua/statusline.lua）と同じパレットの色: 地 bg_bar、左端のかたまり block_fg_dim、
  -- 文字 text_fg_dim、細い区切り block_comment
  local ok, bar = pcall(require, "bar")
  if not ok then
    bar = { r = "\u{e0b0}", rThin = "\u{e0b1}" }
  end
  local status = vim.fn.expand("~/.codex/themes/nix-config-statusline")
  vim.fn.writefile({
    "bar " .. p.bg_bar,
    "block " .. p.block_fg_dim,
    "text " .. p.text_fg_dim,
    "sep " .. p.block_comment,
    -- 区切りの記号（bar コマンドで選んだ形。Codex の nix_statusline.rs が読む）
    "right " .. bar.r,
    "right_thin " .. bar.rThin,
  }, status .. ".tmp")
  os.rename(status .. ".tmp", status)
end

return M

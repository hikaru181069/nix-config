-- ステータスライン（lualine）
-- 左: モード | ブランチ | ファイル名　　右: マクロの記録中 | 診断 | 変更行数 | ファイルの種類 | 位置（%）| 行:列
local p = require("palette")

-- 区切りの形と記号は、bar コマンドで選んだもの（home.nix が lua/bar.lua に書き出す）。
-- 斜め（slant）のときは、ブロックの隣に残像（右下がりの斜め ◣ ◥ を 4 枚）、三角（triangle）のときは前と同じ三角 1 つ
-- まだ bar.lua が無いとき（rebuild の前）は斜め
local ok, bar_shape = pcall(require, "bar")
if not ok then
  bar_shape = { shape = "slant", r = "\u{e0b8}", rThin = "\u{e0b9}", l = "\u{e0be}", lThin = "\u{e0bf}" }
end
local SLANT = bar_shape.shape == "slant"
-- LOWER_LEFT・UPPER_RIGHT は、ブロックの隣の記号（斜めなら ◣ ◥、三角なら ▶ ◀）。RIGHT_THIN・LEFT_THIN は細い区切り
local LOWER_LEFT, UPPER_RIGHT = bar_shape.r, bar_shape.l
local RIGHT_THIN, LEFT_THIN = bar_shape.rThin, bar_shape.lThin

-- バー全体の色（両端のブロック以外）。fg は細い区切りと、選んでいないウィンドウの文字の色
-- 3つのバー（Neovim・tmux・sketchybar）で同じ決まり: 区切りと選んでいないものは comment、情報の文字とアイコンは fg_dim
local bar = { fg = p.text_comment, bg = p.bg_bar }

-- モードごとの名前とブロックの色（隣の三角も同じ色。tmux のセッション名・ユーザー名の三角と同じ）
-- 名前は、モードが変わっても幅が変わらないよう3文字にそろえる
-- ノーマル（と TER）は、tmux のユーザー名・sketchybar の今のアプリの帯と同じ fg_dim（灰色の地に暗い太字）
local normal = { name = "NOR", block = p.block_fg_dim } -- fg_dim をバーの地に寄せて暗くした色（palette.nix）
local function mode(name, color)
  return { name = name, block = color }
end
local modes = {
  n = normal,
  i = mode("INS", p.green), -- 挿入は緑（lualine の標準など、よくある配色。前は水色）
  v = mode("VIS", p.magenta),
  V = mode("VLN", p.magenta), -- 行の選択
  ["\22"] = mode("VBL", p.magenta), -- 矩形の選択（Ctrl-V）
  c = mode("CMD", p.yellow),
  R = mode("REP", p.red),
  t = { name = "TER", block = normal.block },
}
local function current()
  return modes[vim.fn.mode()] or normal
end

-- 部品: モードの色のブロック（両端）。right は右の空き（マスの数）
local function block(component, right)
  return {
    component,
    color = function()
      return { fg = p.bg_bar, bg = current().block, gui = "bold" }
    end,
    padding = { left = 1, right = right or 1 },
  }
end

-- 2つの色（#rrggbb）を t の割合で混ぜる（t = 0 で a、1 で b）
local function mix(a, b, t)
  local out = "#"
  for i = 2, 6, 2 do
    local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
    out = out .. string.format("%02x", math.floor(x + (y - x) * t + 0.5))
  end
  return out
end

-- 部品: ブロックの隣の残像（斜めを 4 枚重ね、モードの色からバーの色へだんだん暗くする。走り抜けたあとの残像のように見せる）
-- 行番号の「今の行に近いほど明るい」（lua/linenr_fade.lua）と同じ考え方。混ぜる割合は、ブロック側から 35%・60%・82%
-- 三角のときは残像なし（ブロックからバーへ 1 枚だけ）
local TRAIL = SLANT and { 0, 0.35, 0.6, 0.82, 1 } or { 0, 1 }
local function trail_color(i)
  return i >= #TRAIL and p.bg_bar or mix(current().block, p.bg_bar, TRAIL[i])
end
-- side が "left" なら左のブロックの右側（◣ を右へ）、"right" なら右のブロックの左側（◥ を左へ）。i は 1〜4（ブロックに近い順）
local function trail(side, i)
  return {
    function()
      return side == "left" and LOWER_LEFT or UPPER_RIGHT
    end,
    color = function()
      return { fg = trail_color(i), bg = trail_color(i + 1) }
    end,
    padding = 0,
  }
end
local function trails(side)
  local list = {}
  for i = 1, #TRAIL - 1 do
    table.insert(list, trail(side, i))
  end
  if side == "right" then
    -- 右側は、バーに近いほう（いちばん暗い）から並べる
    local rev = {}
    for i = #list, 1, -1 do
      table.insert(rev, list[i])
    end
    list = rev
  end
  return list
end

-- 部品: バーの上の文字（ふつうの太さ。太字は両端のモードと行:列のブロックだけ）
local function text(component, options)
  return vim.tbl_extend("force", { component, color = { fg = p.text_fg_dim, bg = bar.bg }, padding = 1 }, options or {})
end

-- 部品: 細い区切り。left は左の空き（マスの数）。cond は出す条件（隣に中身があるときだけ出し、端に浮いた区切りを残さない）
local function separator(glyph, left, cond)
  return {
    function()
      return glyph
    end,
    color = { fg = p.block_comment, bg = bar.bg }, -- comment をバーの地に寄せて暗くした色（palette.nix。tmux・sketchybar の区切りと同じ）
    padding = { left = left or 0, right = 0 },
    cond = cond,
  }
end

-- 変更行数は gitsigns（行の左の変更の印）の数を使う（区切りを出す条件と、表示をそろえるため）
local function git_diff()
  local g = vim.b.gitsigns_status_dict
  if g then
    return { added = g.added, modified = g.changed, removed = g.removed }
  end
end
local function has_branch()
  return (vim.b.gitsigns_head or "") ~= ""
end
local function has_diff()
  local d = git_diff()
  return d ~= nil and ((d.added or 0) + (d.modified or 0) + (d.removed or 0)) > 0
end
local function has_diagnostics()
  return #vim.diagnostic.get(0) > 0
end
local function has_filetype()
  return vim.bo.filetype ~= ""
end
-- マクロの記録中（q で記録しているとき）。noice を使うと、ふつう下に出る「recording @q」が出なくなるので、ここに出す（noice の説明書のすすめ）
local function recording()
  local reg = vim.fn.reg_recording()
  return reg ~= "" and ("\u{f111} REC @" .. reg) or ""
end


-- 部品のない真ん中と、選んでいないウィンドウも同じ色にして、1本のバーに見せる
local section = { a = bar, b = bar, c = bar }

require("lualine").setup({
  options = {
    theme = { normal = section, inactive = section },
    component_separators = "",
    section_separators = "",
    -- ステータスラインは画面のいちばん下に横幅いっぱいの1本だけにし、中身は今いるウィンドウのものに切りかえる（分割しても増えない）
    globalstatus = true,
    -- ツリーと no-neck-pain の余白の下には出さない
    disabled_filetypes = { statusline = { "NvimTree", "no-neck-pain" } },
  },
  sections = {
    lualine_a = {
      block(function()
        -- 日本語の入力（skkeleton）がオンなら、INS の横に今のモードを出す（あ・ア など。lua/skk.lua）
        local skk = package.loaded["skk"] and package.loaded["skk"].mark() or ""
        return (" %s "):format(current().name .. (skk ~= "" and " " .. skk or ""))
      end),
      unpack(trails("left")), -- 表のいちばん最後なので、4 枚とも入る
    },
    lualine_b = {
      text("branch"),
      separator(RIGHT_THIN, nil, has_branch),
      -- ファイル名は、1つ上のフォルダ名も付ける（server/src/index.ts と server/src/db/index.ts のように、同じ名前のファイルを見分けるため）
      text("filename", { path = 4 }),
    },
    lualine_c = {},
    -- ファイルの種類のアイコンは種類ごとの色（タブの行やツリーのアイコンと同じ）。文字は fg_dim
    -- 右のかたまりの左端には区切りを置かない（tmux・sketchybar の右側と同じ）
    -- 左は「どこにいるか」（モード・ブランチ・ファイル名）、右は「今の状態」（記録中・問題・変更・種類・位置）
    -- 問題（エラー・ヒント）を変更の行数より先に置く（今すぐ気にすべき情報なので）
    lualine_x = {
      { recording, color = { fg = p.red, bg = bar.bg, gui = "bold" }, padding = 1 },
      text("diagnostics"),
      separator(LEFT_THIN, nil, function()
        return has_diagnostics() and has_diff()
      end),
      text("diff", { source = git_diff, symbols = { added = "\u{f0fe} ", modified = "\u{f14b} ", removed = "\u{f146} " } }),
      separator(LEFT_THIN, nil, function()
        return (has_diagnostics() or has_diff()) and has_filetype()
      end),
      text("filetype"),
    },
    lualine_y = { separator(LEFT_THIN, 1, has_filetype) },
    lualine_z = vim.list_extend(
      vim.list_extend({ text("progress") }, trails("right")),
      -- 右の空きは1マス少なくする（画面の右端では、Ghostty の余白も同じ色で塗られて右だけ長く見える）
      { block("location", 0) }
    ),
  },
})

-- ツリーのウィンドウは、lualine の代わりに出る標準のステータスラインも空にする
vim.api.nvim_create_autocmd("FileType", {
  pattern = "NvimTree",
  callback = function()
    vim.wo.statusline = " "
  end,
})

-- lualine が描かない部分（左右の分割の境目の真下の1マスと、ツリーの下の帯）も、バーの色にする
-- 決めないと標準のステータスラインの色が見える（GitHub テーマでは青）。ツリーの下は lualine が lualine_transparent の色で塗る
local function fill_statusline()
  for _, name in ipairs({ "StatusLine", "StatusLineNC", "NvimTreeStatusLine", "NvimTreeStatusLineNC", "lualine_transparent" }) do
    vim.api.nvim_set_hl(0, name, bar)
  end
end
fill_statusline()
vim.api.nvim_create_autocmd("ColorScheme", { callback = vim.schedule_wrap(fill_statusline) })

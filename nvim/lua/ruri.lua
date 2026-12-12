-- Ruri（瑠璃。自作の配色）。nvim/colors/ruri.lua から呼ぶ。テーマのファイルは themes/ruri.nix。決めた順番と理由は docs/log.md
-- 方針: 青系・区別がはっきり・深くて鮮やか（宝石のような色）・統一感
--   組み立て方: catppuccin-mocha（土台の12段 crust〜text・14色・どの役に何色を使うか）
--   色の質感: solarized-osaka（深くて鮮やか。明るさの並び コメント < 色 < 文字）
--   コードの作り: tokyonight.nvim（色の一覧を差しこむと、72個のプラグインの細かい色まで決まる）
--
-- 土台の12段: catppuccin-mocha の12段の色みを全段同じだけ回し（背景 284° → 266°。純粋な青のあたり）、鮮やかさを 2倍にし、
--   段と段の明るさの差はそのままで、全体を下にずらした（背景 base の明るさ 0.24 → 0.13）
-- 14色: catppuccin-mocha の14色の色みはそのまま、明るさを全色同じ比率で下げ（平均 0.83 → 0.68。catppuccin の コメント : 色 : 文字 の比率に合わせた）、
--   鮮やかさを全色同じ比率で上げた（1.5 倍）。色ごとの明るさ・鮮やかさの差（rosewater は淡い、red は濃い など）は catppuccin のまま
local M = {}

M.colors = {
  crust = "#00010b", -- いちばん暗い
  mantle = "#010216", -- バー・浮かぶ窓
  base = "#010521", -- メインの背景
  surface0 = "#0a1837", -- カーソル行
  surface1 = "#1b2c4d", -- 選択・行番号
  surface2 = "#2a3f63",
  overlay0 = "#3c5479",
  overlay1 = "#4c6790",
  overlay2 = "#5d7ca6", -- コメント・かっこ
  subtext0 = "#6d90bd",
  subtext1 = "#7fa4d4",
  text = "#8fb8eb", -- 文字
  rosewater = "#c4a7a1",
  flamingo = "#c89495",
  pink = "#ce85bc",
  mauve = "#a66be2", -- キーワード
  red = "#dc427a", -- エラー・組みこみ
  maroon = "#cf657a", -- 引数
  peach = "#dc772b", -- 数字・定数
  yellow = "#cba95b", -- 型
  green = "#59b754", -- 文字列
  teal = "#22b6a5",
  sky = "#00afc4", -- 演算子
  sapphire = "#009bca",
  blue = "#4784eb", -- 関数
  lavender = "#808ae6", -- プロパティ
}

-- 明るい版（ruri-bright）: 明るい場所用。背景とコードの色は同じで、文字の段（subtext0・subtext1・text）を catppuccin と同じ明るさに戻し、
-- コメント・かっこの段（overlay0〜2）を 0.05 だけ明るくした（コードの色より暗いままにする。overlay2 0.58 → 0.63、コードの色は平均 0.67）
M.variants = {
  -- 深い版（ruri-deep）: 土台の12段を、段と段の差はそのままで、全体を 0.03 暗くした（OKLCH の明るさ）。14色は同じ
  -- （0.03 までは背景の青さ（鮮やかさ 0.062）が保たれる。0.06 からは画面で出せる青さに限りがあり、黒に近づく）
  deep = {
    context = "#1d1f51", -- 関数の帯（#24275a を 0.03 暗くした）
    crust = "#000003",
    mantle = "#00000f",
    base = "#000119",
    surface0 = "#05112f",
    surface1 = "#142445",
    surface2 = "#22375a",
    overlay0 = "#344c70",
    overlay1 = "#445e87",
    overlay2 = "#54739d",
    subtext0 = "#6487b3",
    subtext1 = "#769bca",
    text = "#86aee1",
  },
  bright = {
    overlay0 = "#496289",
    overlay1 = "#5a76a0",
    overlay2 = "#6c8bb6",
    subtext0 = "#8db1e0",
    subtext1 = "#a0c6f7",
    text = "#bcdaff",
  },
}

-- variant: nil なら ruri、"bright" なら ruri-bright
function M.load(variant)
  local c = vim.tbl_extend("force", M.colors, M.variants[variant] or {})
  -- tokyonight の色の一覧（名前は tokyonight のもの）に、ruri の色を当てはめる。tokyonight はこれを元に、プラグインごとの細かい色を作る
  local blend = require("tokyonight.util").blend
  package.loaded["tokyonight.colors.ruri"] = {
    bg = c.base,
    bg_dark = c.mantle,
    bg_dark1 = c.crust,
    bg_highlight = c.surface0,
    fg = c.text,
    fg_dark = c.subtext1,
    fg_gutter = c.surface1,
    dark3 = c.surface2,
    dark5 = c.overlay1,
    comment = c.overlay2,
    terminal_black = c.surface2,
    blue = c.blue,
    blue0 = blend(c.blue, 0.45, c.base), -- 青を背景に 45% 混ぜた暗い青（検索・選択の背景など）
    blue1 = c.sapphire,
    blue2 = c.sky,
    blue5 = c.sky,
    blue6 = blend(c.text, 0.4, c.teal), -- teal を文字の色に 40% 寄せた明るい色
    blue7 = blend(c.blue, 0.3, c.base), -- 青を背景に 30% 混ぜた色（差分の背景など）
    cyan = c.sky,
    green = c.green,
    green1 = c.teal,
    green2 = c.teal,
    teal = c.teal,
    magenta = c.mauve,
    magenta2 = c.red,
    purple = c.pink,
    orange = c.peach,
    red = c.red,
    red1 = c.red,
    yellow = c.yellow,
    git = { add = c.green, change = c.blue, delete = c.red },
  }
  require("tokyonight").load({
    style = "ruri",
    cache = false,
    -- コードの色分けは catppuccin-mocha と同じ割り当てにする（Neovim の catppuccin から取り出した 232 か所）
    on_highlights = function(hl)
      for name, attrs in pairs(M.syntax(c)) do
        hl[name] = attrs
      end
      -- インデントの線と、エラー・警告などの印は solarized-osaka の決め方にする（色は ruri のもの）
      --   インデントの線: カーソル行と同じ段（osaka の base03 → ruri の surface0）
      --   今いるかたまりの線: 黄色（色み 95°・明るさ 0.62・鮮やかさ 0.13）の #9e8400。深い青の背景の反対色で、瑠璃の石の金色の粒のような組み合わせ
      --   （peach にして今いる行の番号とそろえる案も使ったが、黄色に戻した）
      --   （見比べたもの: sapphire #009bca・すみれ #5e65be・マゼンタ #8a338c・黄色 #9e8400・暗いオレンジ #c16e2d など）
      --   エラー赤・警告黄・情報青・ヒント青緑（osaka の red・yellow・blue・cyan → ruri の red・yellow・blue・teal）
      --   エラーの横の文字は、その色の文字に、とても暗い同じ色の背景（osaka の 900 の段。背景に 20〜33% 混ぜた明るさ → 28%）
      -- かっこの対応: solarized-osaka と同じく「赤の背景に、同じ赤の淡い文字」の札にする（osaka は red500 の背景に red100 の文字）。
      -- 文字は ruri の red を、osaka の red500 → red100 と同じ比率（明るさ 1.36 倍・鮮やかさ 0.58 倍）で淡くした #ffaec3
      hl.MatchParen = { fg = "#ffaec3", bg = c.red, bold = true }
      -- 関数の帯（画面の上に出る、今いる関数やかたまりの見出し）: solarized-osaka の帯（violet900 #24275a）の明るさ・鮮やかさのまま、
      -- 色みを ruri のすみれ（lavender）にした #24275a（lavender の色み 277° が violet900 と同じなので、osaka と同じ色になった）
      -- 深い版（deep）は土台と同じく 0.03 暗くする（帯は背景の仲間の色なので。黄色の線やかっこの札などの目印は、コードの色と同じくそのまま）
      hl.TreesitterContext = { bg = c.context or "#24275a" }
      -- 折りたたんだ行: solarized-osaka と同じく、土台の段の背景（osaka の base02 → ruri の surface1）に、本文の色の太字
      hl.Folded = { fg = c.text, bg = c.surface1, bold = true }
      -- 探したときの当たり（/ で探す）: ほかの当たりは黄色の背景に暗い文字（前は背景の青にまぎれる暗い青 #213e7c で目立たなかった）。
      -- 今いる当たり（CurSearch）は tokyonight の決め方の peach のままなので、黄色＝ほかの当たり、オレンジ＝今いる当たり で見分けられる
      hl.Search = { fg = c.base, bg = c.yellow }
      hl.SnacksIndent = { fg = c.surface0 }
      hl.SnacksIndentScope = { fg = "#9e8400" }
      for kind, color in pairs({ Error = c.red, Warn = c.yellow, Info = c.blue, Hint = c.teal }) do
        hl["Diagnostic" .. kind] = { fg = color }
        hl["DiagnosticUnderline" .. kind] = { sp = color, undercurl = true }
        hl["DiagnosticVirtualText" .. kind] = { fg = color, bg = blend(color, 0.28, c.base) }
      end
      -- コードの太字・ななめは sora の書き方にする（色は ruri のまま）
      -- sora の書き方は tokyonight の標準（キーワードをななめ）に近く、画面の部品の tokyonight ともそろう
      do
        local sora = require("ruri_sora_style")
        for name, attrs in pairs(M.syntax(c)) do
          local plain = vim.deepcopy(attrs)
          for _, k in ipairs({ "bold", "italic", "underline", "strikethrough" }) do
            plain[k] = nil
          end
          hl[name] = vim.tbl_extend("force", plain, sora[name] or {})
        end
        for name, styles in pairs(sora) do
          if not hl[name] then
            hl[name] = vim.deepcopy(styles)
          end
        end
      end
    end,
  })
  vim.g.colors_name = variant and ("ruri-" .. variant) or "ruri"
end

-- catppuccin-mocha の割り当て（c.名前 は上の14色と12段）
function M.syntax(c)
  return {
    ["@attribute"] = { fg = c.peach },
    ["@attribute.builtin"] = { fg = c.pink },
    ["@attribute.c_sharp"] = { fg = c.yellow },
    ["@boolean"] = { fg = c.peach },
    ["@character"] = { fg = c.teal },
    ["@character.special"] = { fg = c.pink },
    ["@character.special.html"] = { fg = c.red },
    ["@comment"] = { fg = c.overlay2, italic = true },
    ["@comment.documentation"] = { fg = c.overlay2, italic = true },
    ["@comment.error"] = { fg = c.base, bg = c.red },
    ["@comment.hint"] = { fg = c.base, bg = c.blue },
    ["@comment.note"] = { fg = c.base, bg = c.blue },
    ["@comment.todo"] = { fg = c.base, bg = c.flamingo },
    ["@comment.warning"] = { fg = c.base, bg = c.yellow },
    ["@comment.warning.gitcommit"] = { fg = c.yellow },
    ["@conditional"] = { fg = c.mauve, italic = true },
    ["@constant"] = { fg = c.peach },
    ["@constant.builtin"] = { fg = c.peach },
    ["@constant.java"] = { fg = c.teal },
    ["@constant.macro"] = { fg = c.mauve },
    ["@constructor"] = { fg = c.yellow },
    ["@constructor.lua"] = { fg = c.overlay2 },
    ["@constructor.python"] = { fg = c.sky },
    ["@define"] = { fg = c.pink },
    ["@diff.delta"] = { fg = c.blue },
    ["@diff.minus"] = { fg = c.red },
    ["@diff.plus"] = { fg = c.green },
    ["@error"] = { fg = c.red },
    ["@exception"] = { fg = c.mauve },
    ["@field"] = { fg = c.lavender },
    ["@float"] = { fg = c.peach },
    ["@function"] = { fg = c.blue },
    ["@function.builtin"] = { fg = c.peach },
    ["@function.builtin.bash"] = { fg = c.red, italic = true },
    ["@function.call"] = { fg = c.blue },
    ["@function.macro"] = { fg = c.pink },
    ["@function.method"] = { fg = c.blue },
    ["@function.method.call"] = { fg = c.blue },
    ["@function.method.call.php"] = { fg = c.blue },
    ["@function.method.php"] = { fg = c.blue },
    ["@include"] = { fg = c.mauve },
    ["@keyword"] = { fg = c.mauve },
    ["@keyword.conditional"] = { fg = c.mauve, italic = true },
    ["@keyword.conditional.ternary"] = { fg = c.sky },
    ["@keyword.coroutine"] = { fg = c.mauve },
    ["@keyword.debug"] = { fg = c.mauve },
    ["@keyword.directive"] = { fg = c.pink },
    ["@keyword.directive.css"] = { fg = c.mauve },
    ["@keyword.directive.define"] = { fg = c.pink },
    ["@keyword.exception"] = { fg = c.mauve },
    ["@keyword.export"] = { fg = c.mauve },
    ["@keyword.function"] = { fg = c.mauve },
    ["@keyword.import"] = { fg = c.mauve },
    ["@keyword.import.c"] = { fg = c.yellow },
    ["@keyword.import.cpp"] = { fg = c.yellow },
    ["@keyword.modifier"] = { fg = c.mauve },
    ["@keyword.operator"] = { fg = c.mauve },
    ["@keyword.repeat"] = { fg = c.mauve },
    ["@keyword.return"] = { fg = c.mauve },
    ["@keyword.storage"] = { fg = c.mauve },
    ["@keyword.type"] = { fg = c.mauve },
    ["@label"] = { fg = c.sapphire },
    ["@label.yaml"] = { fg = c.yellow },
    ["@lsp.type.class"] = { fg = c.yellow },
    ["@lsp.type.comment"] = { fg = c.overlay2, italic = true },
    ["@lsp.type.decorator"] = { fg = c.peach },
    ["@lsp.type.enum"] = { fg = c.yellow },
    ["@lsp.type.enumMember"] = { fg = c.teal },
    ["@lsp.type.event"] = { fg = c.yellow },
    ["@lsp.type.function"] = { fg = c.blue },
    ["@lsp.type.interface"] = { fg = c.yellow },
    ["@lsp.type.keyword"] = { fg = c.mauve },
    ["@lsp.type.macro"] = { fg = c.mauve },
    ["@lsp.type.method"] = { fg = c.blue },
    ["@lsp.type.modifier"] = { fg = c.mauve },
    ["@lsp.type.namespace"] = { fg = c.yellow, italic = true },
    ["@lsp.type.number"] = { fg = c.peach },
    ["@lsp.type.operator"] = { fg = c.sky },
    ["@lsp.type.parameter"] = { fg = c.maroon },
    ["@lsp.type.property"] = { fg = c.lavender },
    ["@lsp.type.regexp"] = { fg = c.pink },
    ["@lsp.type.string"] = { fg = c.green },
    ["@lsp.type.struct"] = { fg = c.yellow },
    ["@lsp.type.type"] = { fg = c.yellow },
    ["@lsp.type.typeParameter"] = { fg = c.yellow },
    ["@lsp.typemod.function.builtin"] = { fg = c.peach },
    ["@lsp.typemod.function.defaultLibrary"] = { fg = c.peach },
    ["@markup"] = { fg = c.text },
    ["@markup.environment"] = { fg = c.pink },
    ["@markup.environment.name"] = { fg = c.blue },
    ["@markup.heading"] = { fg = c.blue },
    ["@markup.heading.1.delimiter.vimdoc"] = { fg = c.base, bg = c.base },
    ["@markup.heading.1.html"] = { fg = c.text },
    ["@markup.heading.1.markdown"] = { fg = c.red },
    ["@markup.heading.2.delimiter.vimdoc"] = { fg = c.base, bg = c.base, underline = true },
    ["@markup.heading.2.html"] = { fg = c.text },
    ["@markup.heading.2.markdown"] = { fg = c.peach },
    ["@markup.heading.3.html"] = { fg = c.text },
    ["@markup.heading.3.markdown"] = { fg = c.yellow },
    ["@markup.heading.4.html"] = { fg = c.text },
    ["@markup.heading.4.markdown"] = { fg = c.green },
    ["@markup.heading.5.html"] = { fg = c.text },
    ["@markup.heading.5.markdown"] = { fg = c.sapphire },
    ["@markup.heading.6.html"] = { fg = c.text },
    ["@markup.heading.6.markdown"] = { fg = c.lavender },
    ["@markup.heading.html"] = { fg = c.text },
    ["@markup.heading.markdown"] = { bold = true },
    ["@markup.italic"] = { fg = c.red, italic = true },
    ["@markup.link"] = { fg = c.lavender },
    ["@markup.link.label"] = { fg = c.lavender },
    ["@markup.link.label.html"] = { fg = c.text },
    ["@markup.link.url"] = { fg = c.blue, italic = true, underline = true },
    ["@markup.list"] = { fg = c.teal },
    ["@markup.list.checked"] = { fg = c.green },
    ["@markup.list.unchecked"] = { fg = c.overlay1 },
    ["@markup.math"] = { fg = c.blue },
    ["@markup.quote"] = { fg = c.pink },
    ["@markup.raw"] = { fg = c.green },
    ["@markup.strikethrough"] = { fg = c.text, strikethrough = true },
    ["@markup.strong"] = { fg = c.red, bold = true },
    ["@method"] = { fg = c.blue },
    ["@method.call"] = { fg = c.blue },
    ["@method.call.php"] = { fg = c.blue },
    ["@method.php"] = { fg = c.blue },
    ["@module"] = { fg = c.yellow, italic = true },
    ["@module.builtin"] = { fg = c.pink },
    ["@namespace"] = { fg = c.yellow, italic = true },
    ["@number"] = { fg = c.peach },
    ["@number.css"] = { fg = c.peach },
    ["@number.float"] = { fg = c.peach },
    ["@operator"] = { fg = c.sky },
    ["@parameter"] = { fg = c.maroon },
    ["@preproc"] = { fg = c.pink },
    ["@property"] = { fg = c.lavender },
    ["@property.class.css"] = { fg = c.yellow },
    ["@property.css"] = { fg = c.blue },
    ["@property.id.css"] = { fg = c.yellow },
    ["@property.scss"] = { fg = c.blue },
    ["@punctuation"] = { fg = c.overlay2 },
    ["@punctuation.bracket"] = { fg = c.overlay2 },
    ["@punctuation.delimiter"] = { fg = c.overlay2 },
    ["@punctuation.delimiter.regex"] = { fg = c.pink },
    ["@punctuation.special"] = { fg = c.pink },
    ["@repeat"] = { fg = c.mauve },
    ["@storageclass"] = { fg = c.mauve },
    ["@string"] = { fg = c.green },
    ["@string.documentation"] = { fg = c.teal },
    ["@string.escape"] = { fg = c.pink },
    ["@string.plain.css"] = { fg = c.text },
    ["@string.regex"] = { fg = c.pink },
    ["@string.regexp"] = { fg = c.pink },
    ["@string.special"] = { fg = c.pink },
    ["@string.special.path"] = { fg = c.pink },
    ["@string.special.path.gitignore"] = { fg = c.text },
    ["@string.special.symbol"] = { fg = c.flamingo },
    ["@string.special.symbol.ruby"] = { fg = c.flamingo },
    ["@string.special.url"] = { fg = c.blue, italic = true, underline = true },
    ["@string.special.url.html"] = { fg = c.green },
    ["@symbol"] = { fg = c.flamingo },
    ["@symbol.ruby"] = { fg = c.flamingo },
    ["@tag"] = { fg = c.blue },
    ["@tag.attribute"] = { fg = c.yellow, italic = true },
    ["@tag.builtin"] = { fg = c.blue },
    ["@tag.delimiter"] = { fg = c.teal },
    ["@text"] = { fg = c.text },
    ["@text.danger"] = { fg = c.base, bg = c.red },
    ["@text.diff.add"] = { fg = c.green },
    ["@text.diff.delete"] = { fg = c.red },
    ["@text.emphasis"] = { fg = c.red, italic = true },
    ["@text.environment"] = { fg = c.pink },
    ["@text.environment.name"] = { fg = c.blue },
    ["@text.literal"] = { fg = c.green },
    ["@text.math"] = { fg = c.blue },
    ["@text.note"] = { fg = c.base, bg = c.blue },
    ["@text.reference"] = { fg = c.lavender },
    ["@text.strike"] = { fg = c.text, strikethrough = true },
    ["@text.strong"] = { fg = c.red, bold = true },
    ["@text.title"] = { fg = c.blue },
    ["@text.title.1.markdown"] = { fg = c.red },
    ["@text.title.2.markdown"] = { fg = c.peach },
    ["@text.title.3.markdown"] = { fg = c.yellow },
    ["@text.title.4.markdown"] = { fg = c.green },
    ["@text.title.5.markdown"] = { fg = c.sapphire },
    ["@text.title.6.markdown"] = { fg = c.lavender },
    ["@text.todo"] = { fg = c.base, bg = c.flamingo },
    ["@text.todo.checked"] = { fg = c.green },
    ["@text.todo.unchecked"] = { fg = c.overlay1 },
    ["@text.warning"] = { fg = c.base, bg = c.yellow },
    ["@type"] = { fg = c.yellow },
    ["@type.builtin"] = { fg = c.mauve },
    ["@type.css"] = { fg = c.lavender },
    ["@type.definition"] = { fg = c.yellow },
    ["@type.qualifier"] = { fg = c.mauve },
    ["@type.tag.css"] = { fg = c.blue },
    ["@variable"] = { fg = c.text },
    ["@variable.builtin"] = { fg = c.red },
    ["@variable.member"] = { fg = c.lavender },
    ["@variable.parameter"] = { fg = c.maroon },
    ["@variable.parameter.bash"] = { fg = c.green },
    ["@variable.parameter.builtin"] = { fg = c.pink },
    ["Boolean"] = { fg = c.peach },
    ["Character"] = { fg = c.teal },
    ["Comment"] = { fg = c.overlay2, italic = true },
    ["Conditional"] = { fg = c.mauve, italic = true },
    ["Constant"] = { fg = c.peach },
    ["Debug"] = { fg = c.pink },
    ["Define"] = { fg = c.pink },
    ["Delimiter"] = { fg = c.overlay2 },
    ["Exception"] = { fg = c.mauve },
    ["Float"] = { fg = c.peach },
    ["Function"] = { fg = c.blue },
    ["Identifier"] = { fg = c.flamingo },
    ["Include"] = { fg = c.mauve },
    ["Keyword"] = { fg = c.mauve },
    ["Label"] = { fg = c.sapphire },
    ["Macro"] = { fg = c.mauve },
    ["Number"] = { fg = c.peach },
    ["Operator"] = { fg = c.sky },
    ["PreCondit"] = { fg = c.pink },
    ["PreProc"] = { fg = c.pink },
    ["Repeat"] = { fg = c.mauve },
    ["Special"] = { fg = c.pink },
    ["SpecialChar"] = { fg = c.pink },
    ["SpecialComment"] = { fg = c.pink },
    ["Statement"] = { fg = c.mauve },
    ["StorageClass"] = { fg = c.yellow },
    ["String"] = { fg = c.green },
    ["Structure"] = { fg = c.yellow },
    ["Tag"] = { fg = c.lavender, bold = true },
    ["Todo"] = { fg = c.base, bg = c.flamingo, bold = true },
    ["Type"] = { fg = c.yellow },
    ["Typedef"] = { fg = c.yellow },
  }
end

return M

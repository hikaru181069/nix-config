-- Neovim の中で日本語を打つ（skkeleton）
-- mac の日本語入力を使わず、Neovim 自身が変換するので、確定前の文字が画面の端ではみ出したり、下線が付いたりしない
-- 打ち方は SKK という方式: 書いている途中（インサートモード）で Ctrl-J を押すとオン（もう一度でオフ）
--   ふつうに打つと、ひらがなになる（nihongo → にほんご）
--   漢字にしたい言葉は、最初の文字を大文字で打つ（Nihongo）→ スペースで漢字の候補 → Enter で決める
--   カタカナは q で切りかえ（もう一度 q でひらがな）
-- 辞書は Nix で入れた SKK-JISYO.L（home.nix の pkgs.skkDictionaries.l）。動かすには deno が要る（home.nix）
vim.api.nvim_create_autocmd("User", {
  pattern = "skkeleton-initialize-pre",
  callback = function()
    vim.fn["skkeleton#config"]({
      globalDictionaries = { vim.fn.expand("~/.nix-profile/share/skk/SKK-JISYO.L") },
      -- Enter で決めたときに、改行まではしない
      eggLikeNewline = true,
    })
  end,
})
vim.keymap.set({ "i", "c" }, "<C-j>", "<Plug>(skkeleton-toggle)", { desc = "日本語の入力（SKK）のオン・オフ" })

-- 今オンかどうかを一目で分かるようにする
-- 1. オンのあいだ、書いている途中のカーソルを桃色にする（テーマの pink）
-- 2. 下のバーの INS の横に、今のモードを出す（あ・ア など。lua/statusline.lua が M.mark() を読む）
local M = {}
local marks = { hira = "あ", kata = "ア", hankata = "ｱ", zenkaku = "Ａ", abbrev = "aA" }
function M.mark()
  local ok, mode = pcall(vim.fn["skkeleton#mode"])
  return ok and marks[mode] or ""
end

local function set_color()
  vim.api.nvim_set_hl(0, "SkkCursor", { fg = require("palette").bg, bg = require("palette").pink })
end
set_color()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_color })

local default_cursor = vim.o.guicursor
local function update()
  if M.mark() ~= "" then
    -- 書いている途中（i・ci・ve）の細いカーソルに、色を付ける
    vim.o.guicursor = default_cursor .. ",i-ci-ve:ver25-SkkCursor"
  else
    vim.o.guicursor = default_cursor
  end
  pcall(function()
    require("lualine").refresh()
  end)
end
vim.api.nvim_create_autocmd("User", {
  pattern = { "skkeleton-enable-post", "skkeleton-disable-post", "skkeleton-mode-changed" },
  callback = update,
})

return M

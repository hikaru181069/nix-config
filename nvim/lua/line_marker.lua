-- 行に蛍光ペンのような背景の色を付ける（保存はしない。ファイルを閉じると消える）
-- v モードで選んで <leader>m: 選んだ行に色を付ける（全部に色が付いていれば消す）
-- ふつうのモードで <leader>m: 今の行に色を付ける。色の付いた行なら、つながって色が付いているまとまりを全部消す
-- <leader>M: このファイルの色を全部消す
-- 色はテーマの pink の色みのまま、暗いテーマでは背景より少し明るい暗い色、明るいテーマでは背景より少し暗いうすい色にしたもの
-- （orange・マゼンタ・pink・red を見比べて pink にした。背景に色が付くほかの部分（青: 選択・検索、緑・赤・青: 差分）とまぎれにくい）
-- （前は黄色を背景に 22% 混ぜていたが、青い背景だと青と黄色が打ち消し合って灰色に濁った。混ぜずに、色み（OKLCH の H）を保って明るさだけ決める）
-- 行を書き足したり消したりしても、色は正しい行についていく（extmark）
local M = {}

local ns = vim.api.nvim_create_namespace("line_marker")

-- a を b に t だけ寄せた色（"#rrggbb"）
local function mix(a, b, t)
  local function ch(hex, i)
    return tonumber(hex:sub(i, i + 1), 16)
  end
  local out = "#"
  for _, i in ipairs({ 2, 4, 6 }) do
    out = out .. string.format("%02x", math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * t + 0.5))
  end
  return out
end

-- OKLCH（人の目の感じ方に合わせた色の表し方。L 明るさ・C 鮮やかさ・H 色み）と "#rrggbb" の変換
local function to_oklch(hex)
  local function lin(x)
    x = x / 255
    return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
  end
  local r, g, b = lin(tonumber(hex:sub(2, 3), 16)), lin(tonumber(hex:sub(4, 5), 16)), lin(tonumber(hex:sub(6, 7), 16))
  local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
  local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
  local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
  local L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
  local A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
  local B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
  return L, math.sqrt(A * A + B * B), math.atan2(B, A)
end
local function from_oklch(L, C, h)
  local function to_rgb(c)
    local A, B = c * math.cos(h), c * math.sin(h)
    local l = (L + 0.3963377774 * A + 0.2158037573 * B) ^ 3
    local m = (L - 0.1055613458 * A - 0.0638541728 * B) ^ 3
    local s = (L - 0.0894841775 * A - 1.2914855480 * B) ^ 3
    return { 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s, -0.0041960863 * l - 0.7034186147 * m + 1.7076954108 * s }
  end
  -- 画面で出せない色になるときは、色みと明るさはそのままで、鮮やかさを下げる
  local rgb = to_rgb(C)
  for _ = 1, 20 do
    local ok = true
    for _, v in ipairs(rgb) do
      ok = ok and v >= 0 and v <= 1
    end
    if ok then
      break
    end
    C = C * 0.9
    rgb = to_rgb(C)
  end
  local out = "#"
  for _, v in ipairs(rgb) do
    v = math.max(0, math.min(1, v))
    v = v <= 0.0031308 and 12.92 * v or 1.055 * v ^ (1 / 2.4) - 0.055
    out = out .. string.format("%02x", math.floor(v * 255 + 0.5))
  end
  return out
end

local function set_color()
  local p = require("palette")
  local bg_l = to_oklch(p.bg)
  local _, _, h = to_oklch(p.pink)
  -- 暗いテーマ（背景の明るさ 0.5 未満）: 背景より 0.17 明るく（ruri なら #42233a）。明るいテーマ: 背景より 0.06 暗く
  local l = bg_l < 0.5 and bg_l + 0.17 or bg_l - 0.06
  vim.api.nvim_set_hl(0, "LineMarker", { bg = from_oklch(l, 0.06, h) })
end

-- 行（1から数える）に色が付いているか
local function marks_on(buf, line)
  return vim.api.nvim_buf_get_extmarks(buf, ns, { line - 1, 0 }, { line - 1, -1 }, {})
end

local function toggle(first, last)
  local buf = vim.api.nvim_get_current_buf()
  if first > last then
    first, last = last, first
  end
  local all_marked = true
  for line = first, last do
    if #marks_on(buf, line) == 0 then
      all_marked = false
      break
    end
  end
  for line = first, last do
    local existing = marks_on(buf, line)
    if all_marked then
      for _, mark in ipairs(existing) do
        vim.api.nvim_buf_del_extmark(buf, ns, mark[1])
      end
    elseif #existing == 0 then
      vim.api.nvim_buf_set_extmark(buf, ns, line - 1, 0, { line_hl_group = "LineMarker", priority = 50 })
    end
  end
end

function M.setup()
  set_color()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = set_color })
  vim.keymap.set("n", "<leader>m", function()
    local buf = vim.api.nvim_get_current_buf()
    local line = vim.fn.line(".")
    if #marks_on(buf, line) == 0 then
      toggle(line, line)
      return
    end
    -- 色の付いた行なら、上下につながって色が付いているまとまりを、まとめて消す
    local first, last = line, line
    while first > 1 and #marks_on(buf, first - 1) > 0 do
      first = first - 1
    end
    while last < vim.api.nvim_buf_line_count(buf) and #marks_on(buf, last + 1) > 0 do
      last = last + 1
    end
    toggle(first, last)
  end, { desc = "この行にマーカーを引く / 色の付いたまとまりを消す" })
  vim.keymap.set("x", "<leader>m", function()
    local first, last = vim.fn.line("v"), vim.fn.line(".")
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    toggle(first, last)
  end, { desc = "選んだ行にマーカーを引く / 消す" })
  vim.keymap.set("n", "<leader>M", function()
    vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  end, { desc = "このファイルのマーカーを全部消す" })
end

return M

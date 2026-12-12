-- 行番号を、今の行に近いほど明るく、遠いほど暗く描く（今いる場所のまわりだけ数字が浮かび、遠くは夜に溶ける）
-- 行番号の列を自分で描く（statuscolumn）。今の行は今までどおり CursorLineNr の色
-- 明るい端は Comment の色、暗い端はテーマの LineNr の色。STEPS 行離れるまでに、だんだん混ぜて暗くする（それより遠くは暗い端の色）
-- ruri 系のテーマ（ruri・ruri-deep・ruri-bright）のときだけ働く（ユーザーの希望）。ほかのテーマでは、ふつうの行番号
-- 色はテーマの色から作る（テーマを読みこみ直したら作り直す）
local M = {}

local STEPS = 8

local function mix(a, b, t)
  local out = 0
  for shift = 16, 0, -8 do
    local x, y = math.floor(a / 2 ^ shift) % 256, math.floor(b / 2 ^ shift) % 256
    out = out + math.floor(x + (y - x) * t + 0.5) * 2 ^ shift
  end
  return out
end

-- 近さごとの色（LineNrFade1 = 1 行となり 〜 LineNrFade<STEPS> = STEPS 行以上はなれた）
function M.colors()
  local near = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg
  local far = vim.api.nvim_get_hl(0, { name = "LineNr", link = false }).fg
  if not near or not far then
    return
  end
  for i = 1, STEPS do
    vim.api.nvim_set_hl(0, "LineNrFade" .. i, { fg = mix(near, far, (i - 1) / (STEPS - 1)) })
  end
end

-- 1 行ぶんの列（statuscolumn の %! から行ごとに呼ばれる。%! のときだけ、描いている窓が g:statusline_winid で分かる）
local function column()
  local win = vim.g.statusline_winid or 0
  local num = ""
  -- 行番号を出さない窓（ファイルの一覧・ダッシュボードなど）では出さない。折り返した 2 行目以降も出さない
  if (vim.wo[win].number or vim.wo[win].relativenumber) and vim.v.virtnum == 0 then
    local rel = vim.v.relnum
    if rel == 0 then
      num = "%#CursorLineNr#" .. (vim.wo[win].number and vim.v.lnum or 0)
    else
      num = "%#LineNrFade" .. math.min(rel, STEPS) .. "#" .. (vim.wo[win].relativenumber and rel or vim.v.lnum)
    end
  end
  -- 印の列（git・診断など）、右寄せの行番号、すき間 1 マス
  return "%s%=" .. num .. " "
end

-- 描く処理でエラーが出ると、Neovim は行番号の列ごと外してしまうので、エラーのときはふつうの行番号で描く
function M.column()
  local ok, out = pcall(column)
  return ok and out or "%s%=%{v:relnum?v:relnum:v:lnum} "
end

-- 今のテーマが ruri 系なら、近さごとの色を作って行番号の列を自分で描く。ちがえば、ふつうの行番号に戻す
local function apply()
  if (vim.g.colors_name or ""):match("^ruri") then
    M.colors()
    vim.o.statuscolumn = "%!v:lua.require('linenr_fade').column()"
  else
    vim.o.statuscolumn = ""
  end
end

function M.setup()
  apply()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = apply })
end

return M

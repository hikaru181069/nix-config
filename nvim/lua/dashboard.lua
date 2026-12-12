-- 開いたときの画面（snacks のダッシュボード）。完全にふざけた画面（ユーザーの希望）:
-- 宇宙の猫の写真を画面いっぱいに敷き、その上に猫目線のふざけた英語のキーの一覧を、浮かぶ箱で重ねる
-- 写真は Ghostty の画像の機能（kitty graphics）で本物の写真として出す（snacks.image）。tmux の中では snacks が allow-passthrough を自分で付ける
-- Neovim の写真はマスを写真の切れはしでうめる作りで、同じマスに文字は置けないので、文字は浮かぶ窓（箱）にして写真の上に乗せる
-- 写真は公開のリポジトリに入れず、Mac の中の ~/Pictures/nvim-dashboard.jpg を読む（無ければ ふつうのダッシュボード）
-- 写真は画面の形（横長）に合わせて、まん中を magick で切り抜いてから敷く（大きさごとに ~/.cache の中に作って使い回す）
-- 画面の大きさが変わる（tmux でズームする など）とダッシュボードが作り直されるので、そのたび（User SnacksDashboardUpdatePost）に敷き直す
local M = {}

local IMAGE = vim.fn.expand("~/Pictures/nvim-dashboard.jpg")
local MARK = "\u{2800}" -- 写真の場所の目印（見えない文字）

-- tmux の中でも Ghostty だと分かるようにする（tmux は TERM_PROGRAM を tmux に書きかえるので、snacks が Ghostty と気づけない）
vim.env.SNACKS_GHOSTTY = "true"

-- キーと、その動き（ダッシュボードの中で押すと動く）。アイコンは Nerd Font（見えない文字なので文字コードで書く）
-- 魚（md-fish）・肉球（md-paw）・目（md-eye）・ファイルに +（md-file_plus）・飛び立つロケット（md-rocket_launch）
local CAT = "\u{f011b}" -- 猫（md-cat）。いちばん下の一言の先頭
local KEYS = {
  { "\u{f023a}", "f", "Find a File (the cat is watching you)", function() Snacks.dashboard.pick("files") end },
  { "\u{f03e9}", "r", "Recent Files (the cat remembers everything)", function() Snacks.dashboard.pick("oldfiles") end },
  { "\u{f0208}", "g", "Hunt for Text like a cat", function() Snacks.dashboard.pick("live_grep") end },
  { "\u{f0752}", "n", "New File (knock it off the table)", function() vim.cmd("ene | startinsert") end },
  { "\u{f14de}", "q", "Quit (the cat stays in space)", function() vim.cmd("qa") end },
}

local placement = nil -- 今敷いている写真
local box = nil -- 今重ねている箱（浮かぶ窓）

local function has_image()
  return vim.fn.filereadable(IMAGE) == 1
end

-- 写真のない ふつうのダッシュボード（写真が無いとき）
local function plain_sections()
  local keys = {}
  for _, k in ipairs(KEYS) do
    table.insert(keys, { icon = k[1] .. " ", key = k[2], desc = k[3], action = k[4] })
  end
  return { { section = "keys", gap = 0, padding = 1, items = keys } }
end

function M.opts()
  local sections
  if has_image() then
    -- 画面いっぱいを写真の場所にする（作るたびに、窓の高さぶんの目印の行を置く）
    sections = {
      function()
        -- 窓の高さより多めに置く（写真は窓の高さぶんだけ敷く。足りないと下にすき間ができる）
        return { text = string.rep(MARK .. "\n", vim.o.lines) }
      end,
    }
  else
    sections = plain_sections()
  end
  return { enabled = true, sections = sections }
end

local function close()
  if box and vim.api.nvim_win_is_valid(box) then
    vim.api.nvim_win_close(box, true)
  end
  box = nil
  if placement then
    local buf = placement.buf
    pcall(function()
      placement:close()
    end)
    placement = nil
    -- 写真を重ねる印（extmark）は close では消えないことがあるので、まとめて消す
    if buf and vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, vim.api.nvim_create_namespace("snacks.image"), 0, -1)
    end
  end
end

-- 画面の形に合わせて、写真のまん中を切り抜いた画像を作る（作ってあれば、それを使う）
local function cover_image(cols, rows)
  local ratio = 2 -- 1マスの縦横の比（ターミナルの本当の大きさが取れなければ 1 : 2）
  local ok, size = pcall(Snacks.image.terminal.size)
  if ok and size and size.cell_width and size.cell_width > 0 then
    ratio = size.cell_height / size.cell_width
  end
  local w, h = cols * 20, math.floor(rows * 20 * ratio + 0.5)
  local out = vim.fn.stdpath("cache") .. string.format("/dashboard-cover-%dx%d.png", w, h)
  if vim.fn.filereadable(out) == 0 then
    vim.fn.system({ "magick", IMAGE, "-resize", w .. "x" .. h .. "^", "-gravity", "center", "-extent", w .. "x" .. h, out })
  end
  return vim.fn.filereadable(out) == 1 and out or nil
end

-- 写真の上に重ねる、キーの一覧の箱
local function open_box(win)
  local n = 0
  for _, p in ipairs(vim.pack.get()) do
    n = n + (p.active and 1 or 0)
  end
  -- 中身: 「アイコン  キー  説明」の列をそろえ、上下左右に同じだけ余白（上下 1 行・左右 4 マス）を取る
  local PAD = "    "
  local body, marks = {}, {}
  for _, k in ipairs(KEYS) do
    table.insert(body, string.format("%s  %s  %s", k[1], k[2], k[3]))
  end
  table.insert(body, "")
  table.insert(body, string.format("%s  Neovim loaded %d plugins and 1 cat. The cat is unimpressed.", CAT, n))
  local inner = 0
  for _, l in ipairs(body) do
    inner = math.max(inner, vim.fn.strdisplaywidth(l))
  end
  local lines = { "" }
  for i, l in ipairs(body) do
    table.insert(lines, PAD .. l .. string.rep(" ", inner - vim.fn.strdisplaywidth(l)) .. PAD)
    if i <= #KEYS then
      table.insert(marks, { #lines - 1, KEYS[i][2] })
    end
  end
  table.insert(lines, "")
  local width = inner + #PAD * 2
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local ns = vim.api.nvim_create_namespace("dashboard_box")
  for _, m in ipairs(marks) do
    local s = lines[m[1] + 1]:find(" " .. m[2] .. " ", 1, true)
    if s then
      vim.api.nvim_buf_set_extmark(buf, ns, m[1], s, { end_col = s + 1, hl_group = "SnacksDashboardKey" })
    end
    -- アイコンの色（ダッシュボードのアイコンの色）
    vim.api.nvim_buf_set_extmark(buf, ns, m[1], #PAD, { end_col = #PAD + #KEYS[m[1]][1], hl_group = "SnacksDashboardIcon" })
  end
  vim.api.nvim_buf_set_extmark(buf, ns, #lines - 2, 0, { end_col = #lines[#lines - 1], hl_group = "SnacksDashboardFooter" })
  vim.bo[buf].bufhidden = "wipe"
  local h = vim.api.nvim_win_get_height(win)
  local w = vim.api.nvim_win_get_width(win)
  box = vim.api.nvim_open_win(buf, false, {
    relative = "win",
    win = win,
    width = width,
    height = #lines,
    row = math.max(0, h - #lines - 2),
    col = math.max(0, math.floor((w - width) / 2)),
    style = "minimal",
    border = "none", -- 枠線は付けない（付けると、写真とのあいだに余計な黒いふちが出た）。背景の色で塗った箱にする
    focusable = false, -- 表示だけの箱（押すのは f r g n q だけなので、カーソルは入れない）
    zindex = 40,
  })
  vim.wo[box].winhighlight = "Normal:NormalFloat"
end

-- 写真を画面いっぱいに敷いて、キーの一覧の箱を重ねる（前のものは消してから）
local function place(buf)
  close()
  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end
  local cols, rows = vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win)
  local row
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if line:find(MARK, 1, true) then
      row = i
      break
    end
  end
  -- 実際に敷ける行数（窓の高さと、目印の行の数の小さいほう）ちょうどの形で切り抜く（ずれると右や下にすき間ができる）
  local height = row and math.min(rows, vim.api.nvim_buf_line_count(buf) - row + 1) or 0
  local img = row and cover_image(cols, height)
  if img then
    placement = Snacks.image.placement.new(buf, img, {
      pos = { row, 0 },
      range = { row, 0, row + height - 1, 0 },
      width = cols,
      height = height,
      inline = true,
      conceal = true,
    })
  end
  open_box(win)
  -- キー（ダッシュボードの部品の keys を使っていないので、自分で付ける）
  for _, k in ipairs(KEYS) do
    vim.keymap.set("n", k[2], k[4], { buffer = buf, nowait = true, desc = k[3] })
  end
  -- ダッシュボードが出ているあいだは、カーソルを見えなくする（押すのはキーだけなので、カーソルはいらない）
  -- 見えなくする色（blend = 100）をカーソルに使う。ほかのバッファに移ったら（ピッカーなど）元に戻す
  vim.api.nvim_set_hl(0, "DashboardHiddenCursor", { blend = 100, nocombine = true })
  local group = vim.api.nvim_create_augroup("dashboard_cursor", { clear = true })
  local function hide()
    if not M.saved_cursor then
      M.saved_cursor = vim.o.guicursor
    end
    vim.o.guicursor = "a:DashboardHiddenCursor"
  end
  local function show()
    if M.saved_cursor then
      vim.o.guicursor = M.saved_cursor
      M.saved_cursor = nil
    end
  end
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, { group = group, buffer = buf, callback = hide })
  vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave", "BufWipeout" }, { group = group, buffer = buf, callback = show })
  if vim.api.nvim_get_current_buf() == buf then
    hide()
  end
end

function M.setup()
  if not has_image() then
    return
  end
  local timer = vim.uv.new_timer()
  vim.api.nvim_create_autocmd("User", {
    pattern = { "SnacksDashboardOpened", "SnacksDashboardUpdatePost" },
    -- 開いたときは「開いた」と「作り直した」の合図が続けて来るので、最後の合図から少し待って 1 回だけ敷く
    callback = function()
      timer:stop()
      timer:start(
        50,
        0,
        vim.schedule_wrap(function()
          for _, b in ipairs(vim.api.nvim_list_bufs()) do
            if vim.api.nvim_buf_is_loaded(b) and vim.bo[b].filetype == "snacks_dashboard" and vim.fn.bufwinid(b) ~= -1 then
              place(b)
              return
            end
          end
        end)
      )
    end,
  })
  -- ダッシュボードを閉じたら、写真と箱も消し、カーソルを元に戻す
  vim.api.nvim_create_autocmd("User", {
    pattern = "SnacksDashboardClosed",
    callback = function()
      close()
      if M.saved_cursor then
        vim.o.guicursor = M.saved_cursor
        M.saved_cursor = nil
      end
    end,
  })
end

return M

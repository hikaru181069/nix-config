-- デバッガー（nvim-dap と nvim-dap-ui）。TypeScript・JavaScript 用（部品は Nix で入れた vscode-js-debug の js-debug）
-- （ファイル名を debug.lua にすると、Lua に最初からある debug と名前がぶつかるので dap_setup にした）
--
-- 使い方は2つ
--   このファイルを動かす: 今開いているファイルを tsx で動かし、印（ブレークポイント）の行で止める。学習用
--   動いているサーバーにつなぐ: `npx tsx --inspect src/index.ts` のように --inspect を付けて動かしておき、つなぐ（9229 番）
--   tsx と node は、プロジェクトの devShell（direnv）のものを使うので、プロジェクトのフォルダで Neovim を開く
--
-- キー（<leader>d がデバッグのまとまり）
--   <leader>db 印を付ける・外す / <leader>dc 始める・次の印まで進む / <leader>dn 1行進める
--   <leader>di 関数の中に入る / <leader>do 関数から出る / <leader>dq 終わる
--   <leader>dh カーソルの下の変数を見る / <leader>ds 今の変数を全部見る / <leader>du 6つの枠の画面の開閉
local dap = require("dap")
local dapui = require("dapui")

dap.adapters["pwa-node"] = {
  type = "server",
  host = "127.0.0.1",
  port = "${port}",
  executable = { command = "js-debug", args = { "${port}", "127.0.0.1" } },
}

local configurations = {
  {
    type = "pwa-node",
    request = "launch",
    name = "このファイルを動かす（tsx）",
    runtimeExecutable = "npx",
    runtimeArgs = { "tsx" },
    program = "${file}",
    cwd = "${workspaceFolder}",
    sourceMaps = true,
    skipFiles = { "<node_internals>/**", "**/node_modules/**" },
  },
  {
    type = "pwa-node",
    request = "attach",
    name = "動いているサーバーにつなぐ（9229 番）",
    port = 9229,
    cwd = "${workspaceFolder}",
    sourceMaps = true,
    skipFiles = { "<node_internals>/**", "**/node_modules/**" },
  },
}
for _, filetype in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
  dap.configurations[filetype] = configurations
end

-- 変数の中身・呼び出しの流れ・印の一覧を並べた画面（6つの枠）。画面が狭いので、始めても自動では開かない（<leader>du で開く）
-- ふだんは、見たいときだけ小さな窓で見る（<leader>dh でカーソルの下の変数、<leader>ds で今の変数を全部）
dapui.setup()
dap.listeners.before.event_terminated["dapui"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui"] = function()
  dapui.close()
end

-- 左の欄の印: 止める印は赤い ●、今止まっている行は黄色い →
vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticWarn", linehl = "Visual" })

local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { desc = desc })
end
map("<leader>db", dap.toggle_breakpoint, "止める印を付ける・外す")
map("<leader>dc", dap.continue, "デバッグを始める・次の印まで進む")
map("<leader>dn", dap.step_over, "1行進める")
map("<leader>di", dap.step_into, "関数の中に入る")
map("<leader>do", dap.step_out, "関数から出る")
map("<leader>du", dapui.toggle, "6つの枠の画面を開く・閉じる")
local widgets = require("dap.ui.widgets")
-- 止まっていないときは、見る変数が無い（窓を出すと空になる）ので、知らせるだけにする
local function stopped()
  local session = dap.session()
  if session and session.stopped_thread_id then
    return true
  end
  vim.notify("まだ止まっていません（印の行で止まってから使います）")
  return false
end
-- K の説明の窓と同じ動き: 出してもカーソルはコードに残し、カーソルを動かすと自動で消える
map("<leader>dh", function()
  if not stopped() then
    return
  end
  local code_win = vim.api.nvim_get_current_win()
  local view = widgets.hover()
  -- この窓は、下の「外に出たら閉じる」の対象にしない（すぐコードに戻るため）
  vim.b[vim.api.nvim_win_get_buf(view.win)].dap_hover = true
  vim.api.nvim_set_current_win(code_win)
  vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "WinLeave" }, {
    buffer = vim.api.nvim_get_current_buf(),
    once = true,
    callback = function()
      if view.win and vim.api.nvim_win_is_valid(view.win) then
        vim.api.nvim_win_close(view.win, true)
      end
    end,
  })
end, "カーソルの下の変数の中身を見る（カーソルを動かすと消える）")
-- 押すたびに窓が重ならないように、前の窓があれば閉じてから出す
local scopes_view = nil
map("<leader>ds", function()
  if scopes_view then
    pcall(scopes_view.close)
    scopes_view = nil
  end
  if not stopped() then
    return
  end
  scopes_view = widgets.centered_float(widgets.scopes, { border = "rounded" })
end, "今の変数を全部見る（q で閉じる）")
map("<leader>dq", dap.terminate, "デバッグを終わる")

-- デバッガーの小さな窓（<leader>dh・<leader>ds）は、q か Esc で閉じる。カーソルが窓の外に出たら自動で閉じる（残って閉じ方に迷わないように）
vim.api.nvim_create_autocmd("FileType", {
  pattern = "dap-float",
  callback = function(args)
    vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = args.buf, desc = "閉じる" })
    vim.keymap.set("n", "<Esc>", "<Cmd>close<CR>", { buffer = args.buf, desc = "閉じる" })
    vim.api.nvim_create_autocmd("WinLeave", {
      buffer = args.buf,
      once = true,
      callback = function()
        if vim.b[args.buf].dap_hover then
          return
        end
        local win = vim.api.nvim_get_current_win()
        vim.schedule(function()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
        end)
      end,
    })
  end,
})

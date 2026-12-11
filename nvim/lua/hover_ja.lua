-- 関数などの説明の文（LSP の hover。いつもは K で英語のまま出る）を、日本語に訳して浮かぶ窓に出す（<leader>K）
-- 予測（blink.cmp）の候補の説明も、少し止まると日本語に入れかわる（M.blink_draw）
-- 訳すのは translate-shell（trans。Google 翻訳を使う。home.nix で入れている）。インターネットが要る
-- 送るのは説明の文だけ。コードの部分（``` で囲まれた型の書き方など）は、訳すと壊れるので訳さずにそのまま出す
local M = {}

-- LSP の hover の返事から、説明の文（markdown）を取り出す
local function hover_text(result)
  local contents = result and result.contents
  if not contents then
    return nil
  end
  if type(contents) == "string" then
    return contents
  end
  if contents.value then
    return contents.value
  end
  local parts = {}
  for _, item in ipairs(contents) do
    if type(item) == "string" then
      table.insert(parts, item)
    elseif item.value then
      table.insert(parts, "```" .. (item.language or "") .. "\n" .. item.value .. "\n```")
    end
  end
  return table.concat(parts, "\n\n")
end

-- 文を「コード（訳さない）」と「説明（訳す）」のかたまりに分ける
local function split_blocks(text)
  local blocks, current, in_code = {}, {}, false
  local function flush(kind)
    if #current > 0 then
      table.insert(blocks, { kind = kind, lines = current })
      current = {}
    end
  end
  for _, line in ipairs(vim.split(text, "\n", { plain = true })) do
    if line:match("^%s*```") then
      if in_code then
        table.insert(current, line)
        flush("code")
      else
        flush("text")
        table.insert(current, line)
      end
      in_code = not in_code
    else
      table.insert(current, line)
    end
  end
  flush(in_code and "code" or "text")
  return blocks
end

-- 一度訳した文は覚えておく（同じ説明は2回目から待たずに日本語で出る。Neovim を閉じると忘れる）
local cache = {}

-- markdown の文を、コードの部分は残して、説明の部分だけ日本語に訳す。終わったら callback(訳した文) を呼ぶ
function M.translate_markdown(text, callback)
  if cache[text] then
    return callback(cache[text])
  end
  local blocks = split_blocks(text)
  local pending, failed = 0, false
  local function done()
    local out = {}
    for _, block in ipairs(blocks) do
      vim.list_extend(out, block.lines)
    end
    local result = table.concat(out, "\n")
    -- 翻訳に失敗したところがあるときは覚えない（次に見たときに、もう一度訳す）
    if not failed then
      cache[text] = result
    end
    callback(result)
  end
  for _, block in ipairs(blocks) do
    local source = vim.trim(table.concat(block.lines, "\n"))
    if block.kind == "text" and source ~= "" then
      pending = pending + 1
      -- Google 翻訳は、ときどき空の返事（Null response）を返して失敗する。少し待って、3回まで訳し直す
      local function run(attempt)
        vim.system({ "trans", "-b", "-no-autocorrect", ":ja" }, { stdin = source, text = true }, function(r)
          if r.code == 0 and r.stdout and vim.trim(r.stdout) ~= "" then
            block.lines = vim.split(vim.trim(r.stdout), "\n", { plain = true })
          elseif attempt < 3 then
            return vim.defer_fn(function()
              run(attempt + 1)
            end, 400 * attempt)
          else
            failed = true
          end
          pending = pending - 1
          if pending == 0 then
            vim.schedule(done)
          end
        end)
      end
      run(1)
    end
  end
  if pending == 0 then
    vim.schedule(done)
  end
end

-- 覚えている訳があれば返す（無ければ nil）
function M.cached(text)
  return cache[text]
end

local function show(lines)
  vim.lsp.util.open_floating_preview(lines, "markdown", { border = "rounded", max_width = 80, focus_id = "hover_ja" })
end

function M.hover()
  local buf = vim.api.nvim_get_current_buf()
  local params = vim.lsp.util.make_position_params(0, "utf-16")
  vim.lsp.buf_request_all(buf, "textDocument/hover", params, function(results)
    local texts = {}
    for _, res in pairs(results) do
      local t = hover_text(res.result)
      if t and t ~= "" then
        table.insert(texts, t)
      end
    end
    if #texts == 0 then
      vim.schedule(function()
        vim.notify("ここには説明がありません")
      end)
      return
    end
    M.translate_markdown(table.concat(texts, "\n\n"), function(translated)
      show(vim.split(translated, "\n", { plain = true }))
    end)
  end)
end

-- 予測（blink.cmp）の候補の説明の窓を描くとき用（init.lua の completion.documentation.draw から呼ぶ）
-- 訳したことがあれば、すぐ日本語で出す。初めてなら英語のまま出しておき、0.5 秒その候補に止まっていたら訳して入れかえる
-- 0.5 秒待つタイマーは1つを使い回す（vim.defer_fn のタイマーは、時間が来ると閉じられて、あとで止めようとするとエラーになる）
local current = nil
local timer = vim.uv.new_timer()
function M.blink_draw(opts)
  local doc = opts.item.documentation
  local text = type(doc) == "table" and doc.value or doc
  current = opts.item
  if type(text) ~= "string" or text == "" then
    return opts.default_implementation()
  end
  local translated = cache[text]
  if translated then
    return opts.default_implementation({ documentation = { kind = "markdown", value = translated } })
  end
  opts.default_implementation()
  timer:stop()
  local item = opts.item
  timer:start(500, 0, vim.schedule_wrap(function()
    if current ~= item then
      return
    end
    M.translate_markdown(text, function(result)
      -- 訳し終わったときに、まだ同じ候補の説明が出ていれば、日本語に入れかえる
      local win = opts.window
      if current ~= item or not win:is_open() then
        return
      end
      local buf = win:get_buf()
      vim.api.nvim_set_option_value("modifiable", true, { buf = buf })
      opts.default_implementation({ documentation = { kind = "markdown", value = result } })
      vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
      require("blink.cmp.completion.windows.documentation").update_position()
    end)
  end))
end

function M.setup()
  vim.keymap.set("n", "<leader>K", M.hover, { desc = "説明の文を日本語に訳して出す" })
end

return M

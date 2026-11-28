-- Produce foreground ranges for a code block without running filetype plugins.
local api = vim.api
local palette = {}
local buffer = api.nvim_create_buf(false, true)
local directory = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
local aliases = {
  ["c++"] = "cpp",
  js = "javascript",
  jsx = "javascript",
  md = "markdown",
  py = "python",
  rs = "rust",
  sh = "bash",
  ts = "typescript",
  yml = "yaml",
}

local function foreground(capture, language)
  local key = capture .. "." .. language
  if palette[key] ~= nil then
    return palette[key]
  end
  local color = api.nvim_get_hl(0, { name = key, link = false, create = false }).fg
  while color == nil and capture do
    color = api.nvim_get_hl(0, { name = capture, link = false, create = false }).fg
    capture = capture:match("^(.+)%.")
  end
  palette[key] = color or false
  return color
end

local function highlight(request)
  local lang = aliases[request.language] or vim.treesitter.language.get_lang(request.language) or request.language
  if not lang:match("^[%w_%-]+$") then
    return vim.NIL
  end
  local ok, loaded = pcall(vim.treesitter.language.add, lang)
  if not ok or not loaded or not vim.treesitter.query.get(lang, "highlights") then
    return vim.NIL
  end

  vim.treesitter.stop(buffer)
  local lines = vim.split(request.code:gsub("\r\n", "\n"), "\n", { plain = true })
  if lines[#lines] == "" then
    table.remove(lines)
  end
  api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
  local parser = vim.treesitter.get_parser(buffer, lang)
  parser:parse(true)
  local colors, priorities = {}, {}
  for row = 1, #lines do
    colors[row], priorities[row] = {}, {}
  end

  parser:for_each_tree(function(tree, language_tree)
    local language = language_tree:lang()
    local query = vim.treesitter.query.get(language, "highlights")
    if not query then
      return
    end
    for id, node, metadata in query:iter_captures(tree:root(), buffer, 0, #lines) do
      local color = foreground("@" .. query.captures[id], language)
      if color then
        local details = metadata[id] or {}
        local priority = tonumber(metadata.priority or details.priority) or vim.hl.priorities.treesitter
        local start_row, start_col, _, end_row, end_col = unpack(vim.treesitter.get_range(node, buffer, details))
        for row = start_row + 1, math.min(end_row + 1, #lines) do
          local first = row == start_row + 1 and start_col or 0
          local last = row == end_row + 1 and end_col or #lines[row]
          for byte = first + 1, last do
            if priority >= (priorities[row][byte] or 0) then
              colors[row][byte], priorities[row][byte] = color, priority
            end
          end
        end
      end
    end
  end)

  local normal = api.nvim_get_hl(0, { name = "Normal", link = false }).fg
  local result = {}
  for row, line in ipairs(lines) do
    local ranges = {}
    local start, color = 0, colors[row][1] or normal
    for byte = 2, #line + 1 do
      local following = byte <= #line and (colors[row][byte] or normal) or nil
      if following ~= color then
        if color then
          ranges[#ranges + 1] = { start, byte - 1, color }
        end
        start, color = byte - 1, following
      end
    end
    result[row] = ranges
  end
  return result
end

function _G.codex_highlight()
  local file = io.open(directory .. "/request.json", "r")
  if not file then
    return "null"
  end
  local input = file:read("*a")
  file:close()
  local ok, result = pcall(function()
    return vim.json.encode(highlight(vim.json.decode(input)))
  end)
  return ok and result or "null"
end

-- The parent closes the service by exiting, including when Codex is interrupted.
local parent = vim.uv.os_getppid()
local timer = vim.uv.new_timer()
api.nvim_create_autocmd("VimLeavePre", {
  once = true,
  callback = function()
    for _, name in ipairs({ "highlight.lua", "request.json", "ready", "rpc.sock" }) do
      vim.uv.fs_unlink(directory .. "/" .. name)
    end
    vim.uv.fs_rmdir(directory)
  end,
})
timer:start(1000, 1000, vim.schedule_wrap(function()
  if vim.uv.os_getppid() ~= parent then
    vim.cmd("qa!")
  end
end))
vim.fn.writefile({}, directory .. "/ready")

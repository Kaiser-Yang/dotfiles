local u = require('utils')
local source = {}

function source.new() return setmetatable({}, { __index = source }) end

function source:enabled()
  local completion = vim.b.nui_completion
  return u.plugin.has('nui.nvim', false) == true
    and vim.bo.buftype == 'prompt'
    and type(completion) == 'string'
    and completion ~= ''
end

function source:get_trigger_characters() return { '/', '.', '\\', ' ' } end

function source:get_completions(ctx, callback)
  local completion = vim.b[ctx.bufnr].nui_completion
  local col = ctx.cursor[2]
  local before_cursor = ctx.line:sub(1, col)
  local start_col = 0
  local words
  local kind, func = completion:match('^(%w+),(.+)$')

  if kind == 'custom' or kind == 'customlist' then
    local arg_lead = before_cursor:match('%S*$') or ''
    start_col = col - #arg_lead
    local lua_func = func:match('^v:lua%.(.+)')
    local complete = lua_func and assert(loadstring('return ' .. lua_func))() or vim.fn[func]
    words = complete(arg_lead, ctx.line, col)
    if kind == 'custom' then words = vim.split(words, '\n', { trimempty = true }) end
  else
    words = vim.fn.getcompletion(before_cursor, completion, true)
  end

  local range = {
    start = { line = ctx.cursor[1] - 1, character = start_col },
    ['end'] = { line = ctx.cursor[1] - 1, character = col },
  }
  local items = {}
  for _, word in ipairs(words) do
    if type(word) == 'string' then
      table.insert(items, {
        label = word,
        textEdit = { range = range, newText = word },
      })
    end
  end
  callback({ items = items, is_incomplete_forward = true, is_incomplete_backward = true })
end

return source

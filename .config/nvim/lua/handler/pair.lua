local u = require('utils')
local M = {}

local last_count = 1
--- @type table<string, string>
local l = {
  surround_normal = '<plug>(nvim-surround-normal)',
  surround_normal_current = '<plug>(nvim-surround-normal-cur)',
  surround_normal_line = '<plug>(nvim-surround-normal-line)',
  surround_normal_current_line = '<plug>(nvim-surround-normal-cur-line)',
  surround_insert = '<plug>(nvim-surround-insert)',
  surround_insert_line = '<plug>(nvim-surround-insert-line)',
  surround_delete = '<plug>(nvim-surround-delete)',
  surround_change = '<plug>(nvim-surround-change)',
  surround_change_line = '<plug>(nvim-surround-change-line)',
}
local function hack(suffix)
  suffix = suffix or ''
  local op = vim.v.operator
  if op ~= 'g@' then last_count = vim.v.count1 end
  local res
  if op == 'y' then
    res = l['surround_normal' .. suffix]
  elseif op == 'd' then
    res = l['surround_delete' .. suffix]
  elseif op == 'c' then
    res = l['surround_change' .. suffix]
  elseif op == 'g@' and vim.o.operatorfunc:find('nvim%-surround') then
    res = l['surround_normal_current' .. suffix]
  end
  if not res then return false end
  local cnt = (op == 'g@' and last_count or vim.v.count1)
  local key = (cnt > 1 and cnt or '') .. res
  vim.schedule_wrap(u.key.feed)(key, 'n')
  return '<esc>'
end

local keycode_to_function
local function blink_pairs(keycode)
  if keycode_to_function == nil then
    local ops = require('blink.pairs.mappings.ops')
    local rule_lib = require('blink.pairs.rule')
    local rules_by_key = rule_lib.parse(require('blink.pairs.config').mappings.pairs)
    local all_rules = rule_lib.get_all(rules_by_key)
    keycode_to_function = {}
    for key, rules in pairs(rules_by_key) do
      keycode_to_function[vim.keycode(key)] = ops.on_key(key, rules)
    end
    keycode_to_function[vim.keycode('<bs>')] = ops.backspace(all_rules)
    keycode_to_function[vim.keycode('<cr>')] = ops.enter(all_rules)
    keycode_to_function[vim.keycode('<space>')] = ops.space(all_rules)
    for key, direction in pairs({ ['<m-e>'] = 'fwd', ['<m-E>'] = 'rev' }) do
      keycode_to_function[vim.keycode(key)] = function()
        return "<C-g>U<Cmd>lua require('blink.pairs.mappings.wrap.treesitter').wrap('" .. direction .. "')<CR>"
      end
    end
    keycode_to_function[vim.keycode('<m-tab>')] = function()
      local ctx = require('blink.pairs.context').new()
      if not require('blink.pairs.watcher').attach(ctx.bufnr) then return false end
      local pair = ctx.parser.get_surrounding_match_pair(ctx.bufnr, ctx.cursor.row - 1, ctx.cursor.col, true)
      -- Older blink.pairs versions include an opening delimiter under the insert cursor.
      if pair and pair[1].line == ctx.cursor.row - 1 and pair[1].col >= ctx.cursor.col then
        if ctx.cursor.col == 0 then return false end
        pair = ctx.parser.get_surrounding_match_pair(ctx.bufnr, ctx.cursor.row - 1, ctx.cursor.col - 1)
      end
      if not pair or pair[2].line ~= ctx.cursor.row - 1 then return false end
      local closing = pair[2]
      local text = ctx.line:sub(ctx.cursor.col + 1, closing.col + #(closing[2] or closing[1]))
      local distance = vim.fn.strchars(text, 1)
      if distance <= 0 then return false end
      return ops.shift_keycode(distance)
    end
  end
  local handler = keycode_to_function[keycode]
  return handler and handler() or false
end

function M.auto_pair_wrap(key)
  return function()
    local keycode = vim.keycode(key)
    if vim.bo.buftype ~= '' or not u.plugin.has('blink.pairs') or not require('blink.pairs.mappings').is_enabled() then
      return keycode ~= vim.keycode('<m-tab>') and key or false
    end
    return blink_pairs(keycode)
  end
end

function M.surround_visual()
  if not u.plugin.has('nvim-surround') then return false end
  require('nvim-surround')
  return '<plug>(nvim-surround-visual)'
end

function M.surround_visual_line()
  if not u.plugin.has('nvim-surround') then return false end
  require('nvim-surround')
  return '<plug>(nvim-surround-visual-line)'
end

function M.hack_wrap(suffix)
  return function()
    if not u.plugin.has('nvim-surround') then return false end
    require('nvim-surround')
    return hack(suffix)
  end
end

function M.smart_tab_after_indent(previous_indent)
  local cursor_pos = vim.api.nvim_win_get_cursor(0)
  local indent = vim.api.nvim_get_current_line():match('^[ \t]*')
  if cursor_pos[2] < #indent then
    vim.api.nvim_win_set_cursor(0, { cursor_pos[1], #indent })
  elseif vim.fn.indent(cursor_pos[1]) == previous_indent then
    -- Already aligned, or the indent expression could not suggest an indent.
    u.key.feed('<tab>', 'ni')
  end
end

function M.smart_tab()
  local cursor_pos = vim.api.nvim_win_get_cursor(0)
  if vim.api.nvim_get_current_line():sub(1, cursor_pos[2]):match('^%s*$') then
    local indentkeys = vim.bo.indentexpr ~= '' and vim.bo.indentkeys or vim.bo.cindent and vim.bo.cinkeys
    if indentkeys and vim.tbl_contains(vim.split(indentkeys, ','), '!^F') then
      -- Run the native reindent first, then decide whether an ordinary Tab is needed.
      u.key.feed(
        ('<c-f><cmd>lua require("handler.pair").smart_tab_after_indent(%d)<cr>'):format(vim.fn.indent(cursor_pos[1])),
        'ni'
      )
      return true
    end
    return '<tab>'
  end
  return M.auto_pair_wrap('<m-tab>')() or '<tab>'
end

return M

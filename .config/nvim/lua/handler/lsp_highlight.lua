local M = {}
local namespace = vim.api.nvim_create_namespace('lightboat.lsp-pinned-references')
local states = {}
local colors = { '#f38ba8', '#fab387', '#f9e2af', '#a6e3a1', '#89b4fa', '#cba6f7' }

local function set_default_highlights()
  for i, color in ipairs(colors) do
    vim.api.nvim_set_hl(0, 'PinnedLspReference' .. i, { fg = '#1e1e2e', bg = color, default = true })
  end
end

local function group_at_cursor(state, row, col)
  for i, group in ipairs(state.groups) do
    if group.pending and group.row == row and group.col == col then return i end
    for _, id in ipairs(group.marks) do
      local mark = vim.api.nvim_buf_get_extmark_by_id(state.bufnr, namespace, id, { details = true })
      if #mark > 0 then
        local start_row, start_col, details = unpack(mark)
        if
          details
          and details.end_row
          and details.end_col
          and not details.invalid
          and (row > start_row or row == start_row and col >= start_col)
          and (row < details.end_row or row == details.end_row and col < details.end_col)
        then
          return i
        end
      end
    end
  end
end

function M.document_highlight()
  local bufnr = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.lsp.util.buf_clear_references(bufnr)
  local state = states[bufnr]
  if state and group_at_cursor(state, cursor[1] - 1, cursor[2]) then return end
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local win = vim.api.nvim_get_current_win()
  vim.lsp.buf_request(
    bufnr,
    'textDocument/documentHighlight',
    function(client) return vim.lsp.util.make_position_params(win, client.offset_encoding) end,
    function(err, result, ctx)
      if
        err
        or not result
        or vim.api.nvim_get_current_buf() ~= bufnr
        or vim.api.nvim_buf_get_changedtick(bufnr) ~= tick
        or not vim.deep_equal(vim.api.nvim_win_get_cursor(0), cursor)
      then
        return
      end
      -- A manual pin may have been requested while this temporary request was pending.
      state = states[bufnr]
      if state and group_at_cursor(state, cursor[1] - 1, cursor[2]) then return end
      local client = vim.lsp.get_client_by_id(ctx.client_id)
      if client then vim.lsp.util.buf_highlight_references(bufnr, result, client.offset_encoding) end
    end
  )
end

local function remove_group(state, group)
  for i, item in ipairs(state.groups) do
    if item == group then
      table.remove(state.groups, i)
      break
    end
  end
  if group.cancel then group.cancel() end
  if vim.api.nvim_buf_is_valid(state.bufnr) then
    for _, id in ipairs(group.marks) do
      vim.api.nvim_buf_del_extmark(state.bufnr, namespace, id)
    end
  end
end

local function add_mark(state, group, row, col, end_row, end_col)
  local id = vim.api.nvim_buf_set_extmark(state.bufnr, namespace, row, col, {
    end_row = end_row,
    end_col = end_col,
    hl_group = 'PinnedLspReference' .. group.color,
    priority = 200,
    right_gravity = true,
    end_right_gravity = false,
    invalidate = true,
  })
  table.insert(group.marks, id)
end

function M.clear_all(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local state = states[bufnr]
  states[bufnr] = nil
  if state then
    for _, group in ipairs(state.groups) do
      if group.cancel then group.cancel() end
    end
  end
  if vim.api.nvim_buf_is_valid(bufnr) then vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1) end
  return true
end

function M.clear_current()
  local bufnr = vim.api.nvim_get_current_buf()
  local state = states[bufnr]
  if not state then return true end
  local cursor = vim.api.nvim_win_get_cursor(0)
  local index = group_at_cursor(state, cursor[1] - 1, cursor[2])
  if index then remove_group(state, state.groups[index]) end
  return true
end

function M.toggle()
  local state = states[vim.api.nvim_get_current_buf()]
  if state then
    local cursor = vim.api.nvim_win_get_cursor(0)
    local index = group_at_cursor(state, cursor[1] - 1, cursor[2])
    if index then
      remove_group(state, state.groups[index])
      return true
    end
  end
  return M.pin()
end

function M.pin()
  local bufnr = vim.api.nvim_get_current_buf()
  local method = 'textDocument/documentHighlight'
  local has_lsp = #vim.lsp.get_clients({ bufnr = bufnr, method = method }) > 0
  local cursor = vim.api.nvim_win_get_cursor(0)
  if not has_lsp and vim.fn.match(vim.api.nvim_get_current_line():sub(cursor[2] + 1), [[^\k]]) == -1 then
    return true
  end
  local state = states[bufnr]
  if not state then
    state = { bufnr = bufnr, groups = {}, next_color = 1 }
    states[bufnr] = state
  end
  if group_at_cursor(state, cursor[1] - 1, cursor[2]) then return true end
  vim.lsp.util.buf_clear_references(bufnr)
  local group = { marks = {}, pending = true, row = cursor[1] - 1, col = cursor[2], color = state.next_color }
  state.next_color = state.next_color % #colors + 1
  table.insert(state.groups, group)
  if not has_lsp then
    group.pending = false
    local word = vim.fn.expand('<cword>')
    local pattern = [[\C\<\V]] .. vim.fn.escape(word, [[\]]) .. [[\>]]
    local matches = vim.fn.matchbufline(bufnr, pattern, 1, '$')
    -- matchbufline returns dictionaries; Neovim's generated annotation says string[].
    ---@cast matches {lnum: integer, byteidx: integer, text: string}[]
    for _, match in ipairs(matches) do
      add_mark(state, group, match.lnum - 1, match.byteidx, match.lnum - 1, match.byteidx + #match.text)
    end
    if #group.marks == 0 then remove_group(state, group) end
    return true
  end
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local win = vim.api.nvim_get_current_win()
  local encodings = {}
  group.cancel = vim.lsp.buf_request_all(bufnr, method, function(client)
    encodings[client.id] = client.offset_encoding
    return vim.lsp.util.make_position_params(win, client.offset_encoding)
  end, function(results)
    if states[bufnr] ~= state or not vim.tbl_contains(state.groups, group) then return end
    group.pending = false
    group.cancel = nil
    if not vim.api.nvim_buf_is_loaded(bufnr) or vim.api.nvim_buf_get_changedtick(bufnr) ~= tick then
      remove_group(state, group)
      return
    end
    -- Another request for this symbol may have completed while this one was pending.
    if group_at_cursor(state, group.row, group.col) then
      remove_group(state, group)
      return
    end
    local seen = {}
    for client_id, response in pairs(results) do
      if not response.err then
        for _, reference in ipairs(response.result or {}) do
          local range = reference.range
          local start_col = vim.lsp.util._get_line_byte_from_position(bufnr, range.start, encodings[client_id])
          local end_col = vim.lsp.util._get_line_byte_from_position(bufnr, range['end'], encodings[client_id])
          local key = table.concat({ range.start.line, start_col, range['end'].line, end_col }, ':')
          if not seen[key] then
            seen[key] = true
            add_mark(state, group, range.start.line, start_col, range['end'].line, end_col)
          end
        end
      end
    end
    if #group.marks == 0 then remove_group(state, group) end
  end)
  return true
end

local augroup = vim.api.nvim_create_augroup('lsp-pinned-references', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', {
  desc = 'Define fallback colors for pinned LSP references',
  group = augroup,
  callback = set_default_highlights,
})
vim.api.nvim_create_autocmd('BufUnload', {
  desc = 'Clear pinned LSP references and pending requests',
  group = augroup,
  callback = function(ev) M.clear_all(ev.buf) end,
})
set_default_highlights()

return M

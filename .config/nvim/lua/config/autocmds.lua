local u = require('utils')
--- @type integer
local autocmd_group = vim.api.nvim_create_augroup('LightBoatAutocmds', { clear = true })
local loading_views = {}

local function has_file_view(buf)
  -- Plugins may set buftype only after opening their named buffer.
  return u.buffer.normal(buf) and not vim.api.nvim_buf_get_name(buf):match('^%a[%w+.-]*://')
end

vim.api.nvim_create_autocmd({ 'BufWinLeave', 'BufUnload' }, {
  desc = 'Save window view',
  group = autocmd_group,
  callback = function(ev)
    -- :edit reloads the buffer without BufWinLeave; save before its folds are cleared.
    if vim.api.nvim_get_current_buf() ~= ev.buf then return end
    if not has_file_view(ev.buf) or loading_views[ev.buf] then return end
    vim.cmd('silent! mkview')
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  desc = 'Restore window view',
  group = autocmd_group,
  callback = function(ev)
    if not has_file_view(ev.buf) then return end
    local buf, win = ev.buf, vim.api.nvim_get_current_win()
    local cursor = vim.api.nvim_win_get_cursor(win)
    local function load_view()
      loading_views[buf] = nil
      if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then return end
      vim.api.nvim_win_call(win, function()
        -- Preserve jumps made while waiting for the deferred view restore.
        local view = not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(win)) and vim.fn.winsaveview() or nil
        -- View files emit SessionLoadPost, which can make plugins rebuild their windows.
        vim.cmd('silent! noautocmd loadview')
        if view then vim.fn.winrestview(view) end
      end)
    end
    if vim.api.nvim_get_mode().mode:match('^i') then
      loading_views[buf] = true
      vim.schedule(load_view)
    else
      load_view()
    end
  end,
})

vim.api.nvim_create_autocmd('InsertEnter', {
  desc = 'Disable hlsearch when leaving normal mode',
  group = autocmd_group,
  callback = function()
    if u.in_macro_executing() then return end
    vim.schedule_wrap(vim.cmd.nohlsearch)()
  end,
})

vim.api.nvim_create_autocmd('CmdUndefined', {
  desc = 'Remove truly undefined commands from command history',
  group = autocmd_group,
  callback = function(ev)
    local command = ev.match
    vim.schedule(function()
      if command == '' or vim.fn.exists(':' .. command) > 0 then return end
      local latest = vim.fn.histget('cmd', -1)
      if latest ~= '' and latest:find(command, 1, true) then vim.fn.histdel('cmd', -1) end
    end)
  end,
})

local limit = 1024 * 1024 -- 1 MB
local timeout = 300 -- Unit: ms
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight after yanking or putting',
  group = autocmd_group,
  callback = function()
    assert(vim.v.event.regcontents)
    local size = 0
    local should_hl = true
    ---@diagnostic disable-next-line: param-type-mismatch
    for _, line in ipairs(vim.v.event.regcontents) do
      size = size + #line
      if size > limit then
        should_hl = false
        break
      end
    end
    if should_hl then vim.hl.hl_op({ timeout = timeout }) end
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Enable some treesitter features',
  group = autocmd_group,
  callback = function(ev)
    if not vim.api.nvim_buf_is_valid(ev.buf) then return end
    if
      u.enabled('treesitter_highlight')
      and u.treesitter_available(ev.buf, 'highlights')
      -- INFO:
      -- lua, markdown, help and query files will be started by neovim automatically
      and not vim.tbl_contains({ 'lua', 'markdown', 'help', 'query' }, vim.bo[ev.buf].filetype)
    then
      if not vim.v.vim_did_init then
        vim.schedule_wrap(vim.treesitter.start)(ev.buf)
      else
        vim.treesitter.start(ev.buf)
      end
    end
  end,
})

vim.api.nvim_create_autocmd('CursorHold', {
  desc = 'Save',
  group = autocmd_group,
  callback = function()
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if u.buffer.normal(bufnr) and vim.bo[bufnr].modified and vim.bo[bufnr].filetype ~= 'bigfile' then
        vim.api.nvim_buf_call(bufnr, function() vim.cmd('silent! update') end)
      end
    end
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  desc = 'Set winfixbuf for some windows',
  group = autocmd_group,
  callback = function(ev)
    if not vim.tbl_contains(vim.g.winfixbuf_filetypes or {}, vim.bo[ev.buf].filetype) then return end
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if
        vim.api.nvim_win_is_valid(win)
        and vim.api.nvim_win_get_buf(win) == ev.buf
        and vim.wo[win][0].winfixbuf ~= true
      then
        vim.wo[win][0].winfixbuf = true
      end
    end
  end,
})

vim.api.nvim_create_autocmd('BufEnter', {
  group = autocmd_group,
  desc = 'Set key mappings for floating windows',
  callback = function()
    local win = vim.api.nvim_get_current_win()
    local config = vim.api.nvim_win_get_config(win)
    if config.relative == '' then return end
    local buf = vim.api.nvim_win_get_buf(win)
    local existing = vim.fn.maparg('q', 'n', false, true)
    if existing and existing.buffer == 1 then return end
    vim.keymap.set('n', 'q', '<c-w>q', { desc = 'Quit', buf = buf })
  end,
})

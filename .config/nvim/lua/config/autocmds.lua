local u = require('utils')
local loading_views = {}

local function has_file_view(buf)
  -- Plugins may set buftype only after opening their named buffer.
  return u.buffer.normal(buf) and not vim.api.nvim_buf_get_name(buf):match('^%a[%w+.-]*://')
end

vim.api.nvim_create_autocmd({ 'BufWinLeave', 'BufUnload' }, {
  desc = 'Save window view',
  group = _G.autocmd_group,
  callback = function(ev)
    -- :edit reloads the buffer without BufWinLeave; save before its folds are cleared.
    if vim.api.nvim_get_current_buf() ~= ev.buf then return end
    if not has_file_view(ev.buf) or loading_views[ev.buf] then return end
    vim.cmd('silent! mkview')
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  desc = 'Restore window view',
  group = _G.autocmd_group,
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

vim.api.nvim_create_autocmd('PackChanged', {
  desc = 'Build plugins when changed',
  group = _G.autocmd_group,
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name ~= 'nvim-treesitter' or kind == 'update' then
      if not ev.data.active then vim.cmd.packadd(name) end
      u.build_plugin(name)
    end
  end,
})

vim.api.nvim_create_autocmd('InsertEnter', {
  desc = 'Disable hlsearch when leaving normal mode',
  group = _G.autocmd_group,
  callback = function()
    if u.in_macro_executing() then return end
    vim.schedule_wrap(vim.cmd.nohlsearch)()
  end,
})

local limit = 1024 * 1024 -- 1 MB
local timeout = 300 -- Unit: ms
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight after yanking',
  group = _G.autocmd_group,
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
    if should_hl then vim.hl.on_yank({ timeout = timeout }) end
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Enable some treesitter features',
  group = _G.autocmd_group,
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

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'Enable some LSP features',
  group = _G.autocmd_group,
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local highlight_augroup
    if client and client:supports_method('textDocument/documentHighlight', ev.buf) then
      highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd('CursorHold', {
        desc = 'LSP document highlight',
        group = highlight_augroup,
        buffer = ev.buf,
        callback = function() require('handler.lsp_highlight').document_highlight() end,
      })
      vim.api.nvim_create_autocmd({ 'CursorMovedI', 'CursorMovedC', 'CursorMoved', 'ModeChanged', 'BufLeave' }, {
        desc = 'Clear LSP document highlight',
        group = highlight_augroup,
        buffer = ev.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
    if _G.loaded['conform.nvim'] then vim.o.formatexpr = "v:lua.require'conform'.formatexpr()" end
    vim.api.nvim_create_autocmd('LspDetach', {
      desc = 'Clear LSP auto commands',
      group = vim.api.nvim_create_augroup('lsp-detach', { clear = true }),
      callback = function(ev2)
        if highlight_augroup then
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = ev2.buf })
        end
      end,
    })
  end,
})

vim.api.nvim_create_autocmd('CursorHold', {
  desc = 'Save',
  group = _G.autocmd_group,
  callback = function()
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if u.buffer.normal(bufnr) and vim.bo[bufnr].modified and vim.bo[bufnr].filetype ~= 'bigfile' then
        vim.api.nvim_buf_call(bufnr, function() vim.cmd('silent! update') end)
      end
    end
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Guess indent for files',
  group = _G.autocmd_group,
  callback = function(ev)
    if not u.buffer.normal(ev.buf) or not _G.loaded['guess-indent.nvim'] then return end
    require('guess-indent').set_from_buffer(ev.buf, true, true)
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Format on save',
  group = _G.autocmd_group,
  callback = function(ev)
    if not u.enabled('conform') then return end
    require('handler').format({ bufnr = ev.buf, async = false })
  end,
})

vim.api.nvim_create_autocmd('User', {
  desc = 'Set wrap for telescope',
  group = _G.autocmd_group,
  pattern = 'TelescopePreviewerLoaded',
  callback = function() vim.wo.wrap = true end,
})

vim.api.nvim_create_autocmd('QuitPre', {
  desc = 'Quit when there is only nvim-tree',
  group = _G.autocmd_group,
  callback = function()
    if not _G.loaded['nvim-tree.lua'] then return end

    local tree = require('nvim-tree.api').tree
    if not tree.is_visible() then return end

    local winCount = 0
    local lastWinId
    for _, winId in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(winId).focusable then
        local buf = vim.api.nvim_win_get_buf(winId)
        if vim.bo[buf].filetype ~= 'NvimTree' then
          lastWinId = winId
          winCount = winCount + 1
        end
      end
    end

    if winCount == 1 and lastWinId == vim.api.nvim_get_current_win() then
      local treeWidth = vim.api.nvim_win_get_width(tree.winid())
      tree.close()
      -- Reopen the tree if quitting leaves the original window open.
      vim.schedule(function()
        if vim.v.exiting ~= vim.NIL or not vim.api.nvim_win_is_valid(lastWinId) then return end
        vim.api.nvim_win_call(lastWinId, function()
          if not tree.is_visible() then
            tree.open()
            vim.api.nvim_win_set_width(tree.winid(), treeWidth)
          end
        end)
      end)
    end
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  desc = 'Set winbar for competitest windows',
  group = _G.autocmd_group,
  callback = function(ev)
    if vim.bo[ev.buf].filetype ~= 'CompetiTest' then return end
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if
          vim.api.nvim_win_is_valid(win)
          and vim.api.nvim_win_get_buf(win) == ev.buf
          and vim.api.nvim_win_get_config(win).relative == ''
      then
        vim.wo[win][0].signcolumn = 'no'
        vim.wo[win][0].statuscolumn = '%l '
        -- NOTE: we must schedule here to make sure the "competitest_title" is set
        vim.schedule(function()
          if not vim.api.nvim_win_is_valid(win) then return end
          vim.wo[win][0].winbar = table.concat({
            '%#WinBarNC#',
            '%=',
            '%#lualine_a_normal#',
            vim.b[ev.buf].competitest_title or 'CompetiTest',
            '%#WinBarNC#',
            '%=',
            '%*',
          })
        end)
      end
    end
  end,
})

vim.api.nvim_create_autocmd('WinNew', {
  desc = 'Resize nvim-tree when there is only nvim-tree',
  group = _G.autocmd_group,
  callback = function()
    if not _G.loaded['nvim-tree.lua'] then return end
    local tree = require('nvim-tree.api').tree
    if vim.bo[vim.api.nvim_get_current_buf()].filetype ~= 'NvimTree' or not tree.is_visible() then return end
    local normal_win_count = 0
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative == '' then
        normal_win_count = normal_win_count + 1
      end
    end
    if normal_win_count == 2 then vim.cmd('NvimTreeResize 35') end
  end,
})

vim.api.nvim_create_autocmd('BufEnter', {
  desc = "Record last file's name",
  group = _G.autocmd_group,
  callback = function()
    if vim.bo.filetype == 'NvimTree' or vim.api.nvim_buf_get_name(0) == '' then return end
    _G.last_filename = vim.api.nvim_buf_get_name(0)
  end,
})

vim.api.nvim_create_autocmd('BufWinEnter', {
  desc = 'Set winfixbuf for some windows',
  group = _G.autocmd_group,
  callback = function(ev)
    if not vim.tbl_contains({ 'grug-far', 'dap-view', 'CompetiTest' }, vim.bo[ev.buf].filetype) then return end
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

vim.api.nvim_create_autocmd('TermOpen', {
  desc = 'Repmove key mappings for terminal',
  group = _G.autocmd_group,
  callback = function(ev)
    local r = require('handler').repmove
    vim.keymap.set({ 'n', 'x', 'o' }, '[[', r.previous_prompt, { desc = 'Prompt', buf = ev.buf })
    vim.keymap.set({ 'n', 'x', 'o' }, ']]', r.next_prompt, { desc = 'Prompt', buf = ev.buf })
  end,
})

vim.api.nvim_create_autocmd('BufEnter', {
  group = _G.autocmd_group,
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

vim.api.nvim_create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  group = _G.autocmd_group,
  desc = 'Enable/diable diagnostic',
  callback = function(ev) vim.diagnostic.enable(ev.event == 'InsertLeave', { bufnr = ev.buf }) end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Load persistent breakpoints for files',
  group = _G.autocmd_group,
  callback = function(ev)
    if not u.buffer.normal(ev.buf) or not _G.loaded['persistent-breakpoints.nvim'] then return end
    require('persistent-breakpoints.api').load_breakpoints()
  end,
})

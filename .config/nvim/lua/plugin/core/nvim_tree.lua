local autocmd_group = vim.api.nvim_create_augroup('LightBoatNvimTree', { clear = true })
return {
  'nvim-tree/nvim-tree.lua',
  dependencies = {
    'nvim-tree/nvim-web-devicons',
  },
  opts = {
    hijack_cursor = true,
    on_attach = function(buffer)
      local a = require('nvim-tree.api')
      local function opts(desc) return { desc = desc, buffer = buffer, noremap = true, silent = true, nowait = true } end
      local h = require('handler')
      local mapping = {
        { 'n', 'E', a.node.open.toggle_group_empty, opts('Toggle Group Empty') },
        { 'n', '.', a.node.run.cmd, opts('Run Nvim Command') },
        { 'n', 'O', a.node.run.system, opts('System Open') },
        { 'n', 'o', a.node.open.edit, opts('Open') },
        -- HACK: this should be focusable by pressing K again
        { 'n', 'K', a.node.show_info_popup, opts('Info') },
        { 'n', '<2-leftmouse>', a.node.open.edit, opts('Open') },
        { 'n', '<c-t>', a.node.open.tab, opts('New Tab') },
        { 'n', '<c-s>', a.node.open.horizontal, opts('Horizontal Split') },
        { 'n', '<c-v>', a.node.open.vertical, opts('Vertical Split') },
        { 'n', 'H', a.node.collapse, opts('Collapse') },
        { 'n', 'L', a.node.expand, opts('Expand') },

        { 'n', 'g?', a.tree.toggle_help, opts('Help') },
        { 'n', '<f1>', a.tree.toggle_help, opts('Help') },
        { 'n', '<f5>', a.tree.reload, opts('Refresh') },
        { 'n', 'q', a.tree.close, opts('Quit') },
        { 'n', 's', a.tree.search_node, opts('Search') },

        { 'n', 'a', a.fs.create, opts('Create') },
        { 'n', 'r', a.fs.rename, opts('Rename') },
        { 'n', 'p', a.fs.paste, opts('Paste') },
        { { 'n', 'x' }, 'y', a.fs.copy.node, opts('Yank') },
        { { 'n', 'x' }, 'd', a.fs.remove, opts('Delete') },
        { { 'n', 'x' }, 'x', a.fs.cut, opts('Cut') },

        { 'n', '[g', h.repmove.nvim_tree_previous_git, opts('Previous Git') },
        { 'n', ']g', h.repmove.nvim_tree_next_git, opts('Next Git') },
        { 'n', ']d', h.repmove.nvim_tree_next_diagnostic, opts('Next Diagnostic') },
        { 'n', '[d', h.repmove.nvim_tree_previous_diagnostic, opts('Previous Diagnostic') },

        { 'n', 'Y', h.tree.copy_node_information, opts('Yank Node Information') },
        { 'n', 'l', h.tree.open_folder_or_preview, opts('Open Folder or Preview') },
        { 'n', 'h', h.tree.collapse_or_go_to_parent, opts('Collapse or Go to Parent') },
        { 'n', '<cr>', h.tree.cd_or_open, opts('CD or Open') },
        { 'n', '<bs>', h.tree.cd_parent_directory, opts('CD parrent directory') },
        { { 'n', 'x' }, 't', h.tree.copy, opts('Copy') },
        { { 'n', 'x' }, 'm', h.tree.move, opts('Move') },

        { 'x', 'b', a.marks.toggle, opts('Toggle Bookmark') },
        { 'n', 'bb', a.marks.toggle, opts('Toggle Bookmark') },
        { 'n', 'bd', a.marks.bulk.delete, opts('Delete Bookmarked') },
        { 'n', 'bm', a.marks.bulk.move, opts('Move Bookmarked') },
        -- TODO: this is not supported now
        -- { 'n', 'bt', a.marks.bulk.copy, opts('Copy Bookmarked') },
        { 'n', 'bc', a.marks.clear, opts('Clear Bookmark') },

        { 'n', 'M', a.filter.no_bookmark.toggle, opts('Toggle Filter: No Bookmark') },
        { 'n', 'B', a.filter.no_buffer.toggle, opts('Toggle Filter: No Buffer') },
        { 'n', 'C', a.filter.git.clean.toggle, opts('Toggle Filter: Git Clean') },
        { 'n', 'I', a.filter.git.ignored.toggle, opts('Toggle Filter: Git Ignored') },
        { 'n', 'D', a.filter.dotfiles.toggle, opts('Toggle Filter: Dotfiles') },
        { 'n', 'U', a.filter.custom.toggle, opts('Toggle Filter: Custom') },
        { 'n', 'f', a.filter.live.start, opts('Live Filter: Start') },
        { 'n', 'F', a.filter.live.clear, opts('Live Filter: Clear') },
      }
      for _, m in ipairs(mapping) do
        vim.keymap.set(unpack(m))
      end
    end,
    view = {
      number = true,
      relativenumber = true,
      width = 35,
    },
    renderer = {
      group_empty = true,
      indent_markers = { enable = true },
      -- Summary of hidden nodes
      hidden_display = 'all',
    },
    diagnostics = {
      enable = true,
      show_on_dirs = true,
      -- Use icons from 'vim.diagnostics'
      diagnostic_opts = true,
    },
    modified = { enable = true },
    filters = {
      dotfiles = false,
      git_ignored = false,
      custom = {
        '^\\.git/info/refs$',
        '^\\.git/logs',
        '^\\.git/modules',
        '^\\.git/objects',
        '^\\.git/refs',
        '^\\.git/COMMIT_EDITMSG$',
        '^\\.git/FETCH_HEAD$',
        '^\\.git/HEAD$',
        '^\\.git/index$',
        '^\\.git/ORIG_HEAD$',
        '^\\.git/packed\\-refs$',
        '^\\.git/.*\\.lock$',
      },
    },
    actions = {
      file_popup = { open_win_config = { border = vim.o.winborder } },
      open_file = {
        quit_on_open = true,
        resize_window = false,
        window_picker = {
          exclude = {
            filetype = {},
            buftype = { 'nofile', 'terminal', 'quickfix', 'prompt' },
          },
        },
      },
    },
  },
  config = function(_, opts)
    local u = require('utils')
    require('nvim-tree').setup(opts)
    vim.api.nvim_create_autocmd('WinNew', {
      desc = 'Resize nvim-tree when there is only nvim-tree',
      group = autocmd_group,
      callback = function()
        if not u.plugin.has('nvim-tree.lua', false) then return end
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

    --- @type string?
    _G.last_filename = nil
    vim.api.nvim_create_autocmd('BufEnter', {
      desc = "Record last file's name",
      group = autocmd_group,
      callback = function()
        if vim.bo.filetype == 'NvimTree' or vim.api.nvim_buf_get_name(0) == '' then return end
        _G.last_filename = vim.api.nvim_buf_get_name(0)
      end,
    })

    vim.api.nvim_create_autocmd('QuitPre', {
      desc = 'Quit when there is only nvim-tree',
      group = autocmd_group,
      callback = function()
        if not u.plugin.has('nvim-tree.lua', false) then return end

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
                vim.api.nvim_win_resize(tree.winid(), treeWidth, -1)
              end
            end)
          end)
        end
      end,
    })
  end,
}

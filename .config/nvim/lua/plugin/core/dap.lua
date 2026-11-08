local autocmd_group = vim.api.nvim_create_augroup('LightBoatDap', { clear = true })
return {
  'mfussenegger/nvim-dap',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'mayromr/blink-cmp-dap',
    'igorlfs/nvim-dap-view',
    'Weissle/persistent-breakpoints.nvim',
    'leoluz/nvim-dap-go',
    'julianolf/nvim-dap-lldb',
    'MunifTanjim/nui.nvim',
    'mason-org/mason.nvim',
  },
  opts = {
    winbar = {
      show = true,
      sections = { 'console', 'scopes', 'watches', 'breakpoints', 'repl', 'threads', 'exceptions' },
      base_sections = {
        breakpoints = { label = 'Breakpoint', keymap = 'B' },
        scopes = { label = 'Scope', keymap = 'S' },
        exceptions = { label = 'Exception', keymap = 'E' },
        watches = { label = 'Watch', keymap = 'W' },
        threads = { label = 'Thread', keymap = 'T' },
        repl = { label = 'REPL', keymap = 'R' },
        sessions = { label = 'Session', keymap = 'K' },
      },
      default_section = 'scopes',
      controls = {
        enabled = true,
        position = 'right',
        buttons = {
          'terminate',
          'play',
          'run_last',

          'disconnect',

          'step_back',
          'step_over',
          'step_into',
          'step_out',
        },
      },
    },
    icons = (function()
      local fc = vim.opt.fillchars:get() or {}
      local collapsed = fc.foldclose or ''
      local expanded = fc.foldopen or ''
      return {
        collapsed = collapsed .. ' ',
        expanded = expanded .. ' ',
      }
    end)(),
    help = { border = vim.o.winborder },
    keymaps = {
      scopes = {
        toggle = { 'l', 'h', '<cr>', '<2-leftmouse>' },
        jump_to_parent = '[[',
        set_value = 's',
      },
      watches = {
        toggle = { 'l', 'h', '<cr>', '<2-leftmouse>' },
        jump_to_parent = '[[',
        set_value = 's',
        copy_value = 'c',
        delete_expression = 'd',
        append_expression = 'a',
        insert_expression = 'i',
        edit_expression = 'e',
      },
      hover = {
        quit = 'q',
        toggle = { 'l', 'h', '<cr>', '<2-leftmouse>' },
        jump_to_parent = '[[',
        set_value = 's',
      },
      help = { quit = 'q' },
      console = { next_session = {}, prev_session = {} },
      threads = {
        toggle_subtle_frames = 't',
        filter = 'f',
        invert_filter = 'o',
        jump_to_frame = { '<cr>', '<2-leftmouse>' },
        force_jump = '<c-w><cr>',
      },
      exceptions = { toggle_filter = { 'l', 'h', '<cr>', '<2-leftmouse>' } },
      sessions = { switch_session = {} },
      breakpoints = {
        delete_breakpoint = 'd',
        jump_to_breakpoint = { '<cr>', '<2-leftmouse>' },
        force_jump = '<c-w><cr>',
      },
      base = {
        next_view = {},
        prev_view = {},
        jump_to_first = {},
        jump_to_last = {},
        help = { 'g?', '<f1>' },
        quit = 'q',
      },
    },
    virtual_text = { enabled = true },
  },
  config = function(_, opts)
    require('dap-go').setup()
    require('dap-lldb').setup()
    require('dap-view.base.keymaps').quit = { action = '<c-w>q', desc = 'quit' }
    require('dap-view').setup(opts)
    local dap = require('dap')
    require('dap.ext.vscode').json_decode = function(str)
      return vim.json.decode(require('plenary.json').json_strip_comments(str))
    end
    local view = function()
      local winnr = require('dap-view.state').winnr
      local dap_view_visible = winnr and vim.api.nvim_win_is_valid(winnr)
      if not dap_view_visible then require('handler').dap.toggle_dap_view() end
    end
    local u = require('utils')
    require('persistent-breakpoints').setup()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if u.buffer.normal(buf) then
        vim.api.nvim_buf_call(buf, require('persistent-breakpoints.api').load_breakpoints)
      end
    end
    vim.api.nvim_create_autocmd('BufReadPost', {
      desc = 'Load persistent breakpoints for files',
      group = autocmd_group,
      callback = function(ev)
        if not u.buffer.normal(ev.buf) or not u.plugin.has('persistent-breakpoints.nvim', false) then return end
        require('persistent-breakpoints.api').load_breakpoints()
      end,
    })
    dap.listeners.after.event_initialized.view = view
  end,
}

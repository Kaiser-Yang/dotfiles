local u = require('utils')
u.gh('saghen/blink.indent')

-- BUG: https://github.com/saghen/blink.indent/issues/47
require('blink.indent').setup({
  -- BUG: The default mappings can not be disabled, this is a bug
  mappings = {
    object_scope = '',
    object_scope_with_border = '',
    goto_top = '',
    goto_bottom = '',
  },
  static = {
    whitespace_char = '·',
    char = '│',
  },
  scope = {
    enabled = true,
    char = '│',
    priority = 1000,
    indent_at_cursor = true,
    highlights = {
      'BlinkIndentRed',
      'BlinkIndentOrange',
      'BlinkIndentYellow',
      'BlinkIndentBlue',
      'BlinkIndentCyan',
      'BlinkIndentPurple',
    },
    underline = {
      enabled = true,
      highlights = {
        'BlinkIndentRedUnderline',
        'BlinkIndentOrangeUnderline',
        'BlinkIndentYellowUnderline',
        'BlinkIndentBlueUnderline',
        'BlinkIndentCyanUnderline',
        'BlinkIndentPurpleUnderline',
      },
    },
  },
})

-- Let inline hints inherit scope underlines instead of replacing them.
local inlay_hint_ns = vim.api.nvim_get_namespaces()['nvim.lsp.inlayhint']
vim.api.nvim_set_decoration_provider(vim.api.nvim_create_namespace('LightBoatInlayHint'), {
  on_start = function() return _G.loaded ~= nil and _G.loaded['blink.indent'] == true end,
  on_win = function(_, _, bufnr, topline, botline)
    local marks = vim.api.nvim_buf_get_extmarks(bufnr, inlay_hint_ns, { topline, 0 }, { botline, -1 }, {
      details = true,
      type = 'virt_text',
    })
    for _, mark in ipairs(marks) do
      local details = mark[4]
      if details and details.virt_text_pos == 'inline' and details.hl_mode ~= 'combine' then
        vim.api.nvim_buf_set_extmark(bufnr, inlay_hint_ns, mark[2], mark[3], {
          id = mark[1],
          virt_text = details.virt_text,
          virt_text_pos = 'inline',
          hl_mode = 'combine',
          priority = details.priority,
          right_gravity = details.right_gravity,
        })
      end
    end
    return false
  end,
})

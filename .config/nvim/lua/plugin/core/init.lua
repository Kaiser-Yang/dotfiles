return {
  -- Completion engine (blink)
  require('plugin.core.blink_cmp'),
  -- Indent guides (indent lines)
  require('plugin.core.blink_indent'),
  -- Auto pairs and rainbow highlighting
  require('plugin.core.blink_pairs'),
  -- Code formatter
  require('plugin.core.conform'),
  -- Debug Adapter Protocol (DAP) integration
  require('plugin.core.dap'),
  -- Git signs in the gutter + hunk actions (per buffer)
  require('plugin.core.gitsigns'),
  -- Detect/guess indentation style per buffer
  require('plugin.core.guess_indent'),
  -- LSP defaults and activation
  require('plugin.core.lspconfig'),
  -- TODO:
  -- Global keymaps manager / layer system
  require('plugin.core.maplayer'),
  -- Install language servers, formatters, and debuggers
  require('plugin.core.mason'),
  -- File explorer
  require('plugin.core.nvim_tree'),
  -- Repeat last motion with `;` and `,`
  require('plugin.core.repmove'),
  -- Git conflict resolver
  require('plugin.core.resolve'),
  -- Add/delete/change surrounding pairs
  require('plugin.core.surround'),
  -- Fuzzy finder / pickers (Telescope)
  require('plugin.core.telescope'),
}

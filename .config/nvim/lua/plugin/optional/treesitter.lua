return {
  'nvim-treesitter/nvim-treesitter',
  cond = vim.fn.executable('tree-sitter') == 1 and #vim.g.treesitter_ensure_installed > 0,
  build = ':TSUpdate',
  version = 'main',
  event = 'VeryLazy',
  config = function()
    local ts = require('nvim-treesitter')
    local installed = ts.get_installed()
    local not_installed = vim.tbl_filter(
      function(lang) return not vim.tbl_contains(installed, lang) end,
      vim.g.treesitter_ensure_installed
    )
    if #not_installed > 0 then ts.install(not_installed) end
  end,
}

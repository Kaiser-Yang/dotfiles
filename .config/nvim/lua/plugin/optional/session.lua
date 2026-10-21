local u = require('utils')
u.gh('nvim-lua/plenary.nvim')
u.gh('nvim-telescope/telescope.nvim')
u.gh('rmagatti/auto-session')

require('auto-session').setup({
  auto_save = vim.fs.root(0, '.git'),
  auto_create = vim.fs.root(0, '.git'),
  auto_restore = vim.fs.root(0, '.git'),
  save_and_restore_shada = true,
})

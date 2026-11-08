return {
  'lewis6991/gitsigns.nvim',
  cond = vim.fs.root(0, '.git') ~= nil,
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    attach_to_untracked = true,
    current_line_blame = false,
    current_line_blame_opts = { delay = vim.o.updatetime },
    preview_config = { border = vim.o.winborder or nil },
  },
}

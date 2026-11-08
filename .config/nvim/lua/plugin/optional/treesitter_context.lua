return {
  'nvim-treesitter/nvim-treesitter-context',
  event = 'VeryLazy',
  opts = { max_lines = math.max(vim.o.scrolloff, 5) },
}

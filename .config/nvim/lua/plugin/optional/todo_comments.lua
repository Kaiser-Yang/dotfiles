return {
  'folke/todo-comments.nvim',
  dependencies = {
    'nvim-lua/plenary.nvim',
  },
  event = { 'BufReadPost', 'BufNewFile' },
  opts = { signs = false, highlight = { multiline = false, after = '' } },
}

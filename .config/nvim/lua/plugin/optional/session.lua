local enabled = vim.fn.argc(-1) == 0 and vim.fs.root(vim.fn.getcwd(), '.git') ~= nil
return {
  cond = enabled,
  lazy = false,
  'rmagatti/auto-session',
  dependencies = {
    'nvim-lua/plenary.nvim',
  },
  opts = {
    session_lens = { picker = 'telescope', load_on_setup = false },
    auto_save = enabled,
    auto_create = enabled,
    auto_restore = enabled,
    save_and_restore_shada = true,
  },
  priority = -1,
}

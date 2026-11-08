local in_git_repo = vim.fs.root(0, '.git') ~= nil
return {
  cond = in_git_repo,
  lazy = false,
  'rmagatti/auto-session',
  dependencies = {
    'nvim-lua/plenary.nvim',
  },
  opts = {
    session_lens = { picker = 'telescope', load_on_setup = false },
    auto_save = in_git_repo,
    auto_create = in_git_repo,
    auto_restore = in_git_repo,
    save_and_restore_shada = true,
  },
  priority = -1,
}

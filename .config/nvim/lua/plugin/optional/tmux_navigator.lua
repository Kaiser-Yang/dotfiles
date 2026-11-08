return {
  'christoomey/vim-tmux-navigator',
  cmd = { 'TmuxNavigateLeft', 'TmuxNavigateDown', 'TmuxNavigateUp', 'TmuxNavigateRight', 'TmuxNavigatePrevious' },
  init = function()
    vim.g.tmux_navigator_no_mappings = true
    vim.g.tmux_navigator_preserve_zoom = true
  end,
}

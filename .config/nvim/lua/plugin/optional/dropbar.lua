return {
  'Bekaboo/dropbar.nvim',
  dependencies = {
    require('plugin.core.fzf_native'),
  },
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {},
}

return {
  'saghen/blink.pairs',
  build = function() require('blink.pairs').download():pwait() end,
  version = vim.version.range('*'),
  dependencies = {
    'saghen/blink.lib',
  },
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    mappings = {
      enabled = false,
      cmdline = false,
      backspace = { overjumps = true },
      fly = { enabled = true },
      pairs = {},
    },
    highlights = {
      enabled = true,
      cmdline = true,
      groups = {
        'BlinkPairsRed',
        'BlinkPairsOrange',
        'BlinkPairsYellow',
        'BlinkPairsBlue',
        'BlinkPairsCyan',
        'BlinkPairsPurple',
      },
      unmatched_group = 'BlinkPairsUnmatched',
      matchparen = {
        enabled = false,
        cmdline = false,
        include_surrounding = false,
        group = 'BlinkPairsMatchParen',
        priority = 250,
      },
    },
  },
  config = function(_, opts)
    if not require('blink.pairs').library_available() then require('blink.pairs').download():pwait() end

    require('blink.pairs').setup(opts)
  end,
}

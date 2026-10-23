local u = require('utils')
u.gh('saghen/blink.lib')
u.gh('saghen/blink.pairs', vim.version.range('*'))

if not require('blink.pairs').library_available() then u.build_plugin('blink.pairs') end

require('blink.pairs').setup({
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
})

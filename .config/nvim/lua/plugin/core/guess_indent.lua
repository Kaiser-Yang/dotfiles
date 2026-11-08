return {
  'NMAC427/guess-indent.nvim',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = { on_tab_options = { expandtab = false, shiftwidth = 0, softtabstop = 0, tabstop = 8 } },
  config = function(_, opts)
    local u = require('utils')
    local g = require('guess-indent')
    local autocmd_group = vim.api.nvim_create_augroup('LightBoatGuessIndent', { clear = true })
    g.setup(opts)
    -- Reapply after filetype scripts or EditorConfig change buffer options.
    vim.api.nvim_create_autocmd('FileType', {
      desc = 'Guess indent for files',
      group = autocmd_group,
      callback = function(ev)
        if not u.buffer.normal(ev.buf) or not u.plugin.has('guess-indent.nvim', false) then return end
        require('guess-indent').set_from_buffer(ev.buf, true, true)
      end,
    })
  end,
}

local u = require('utils')
local autocmd_group = vim.api.nvim_create_augroup('LightBoatGuessIndent', { clear = true })
u.gh('NMAC427/guess-indent.nvim')
local g = require('guess-indent')
g.setup({ on_tab_options = { expandtab = false, shiftwidth = 0, softtabstop = 0, tabstop = 8 } })
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if u.buffer.normal(buf) then g.set_from_buffer(buf, true, true) end
end

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Guess indent for files',
  group = autocmd_group,
  callback = function(ev)
    if not u.buffer.normal(ev.buf) or not _G.loaded['guess-indent.nvim'] then return end
    require('guess-indent').set_from_buffer(ev.buf, true, true)
  end,
})

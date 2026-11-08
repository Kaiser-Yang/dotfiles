local u = require('utils')
local autocmd_group = vim.api.nvim_create_augroup('LightBoatRepmove', { clear = true })
u.gh('Kaiser-Yang/repmove.nvim')

local function set_terminal_keymaps(buf)
  local r = require('handler').repmove
  vim.keymap.set({ 'n', 'x', 'o' }, '[[', r.previous_prompt, { desc = 'Prompt', buf = buf })
  vim.keymap.set({ 'n', 'x', 'o' }, ']]', r.next_prompt, { desc = 'Prompt', buf = buf })
end

vim.api.nvim_create_autocmd('TermOpen', {
  desc = 'Repmove key mappings for terminal',
  group = autocmd_group,
  callback = function(ev) set_terminal_keymaps(ev.buf) end,
})

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == 'terminal' then set_terminal_keymaps(buf) end
end

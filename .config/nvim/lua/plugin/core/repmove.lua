local autocmd_group = vim.api.nvim_create_augroup('LightBoatRepmove', { clear = true })
return {
  'Kaiser-Yang/repmove.nvim',
  event = 'TermOpen',
  config = function()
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
  end,
}

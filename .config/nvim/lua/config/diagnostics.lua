local sev = vim.diagnostic.severity
local autocmd_group = vim.api.nvim_create_augroup('LightBoatDiagnostics', { clear = true })
vim.diagnostic.config({
  jump = {
    on_jump = function(diagnostic, bufnr)
      if not diagnostic then return end
      vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
    end,
  },
  virtual_text = true,
  severity_sort = true,
  signs = {
    text = {
      [sev.ERROR] = '',
      [sev.WARN] = '',
      [sev.INFO] = '',
      [sev.HINT] = '',
    },
  },
})

vim.api.nvim_create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
  group = autocmd_group,
  desc = 'Enable/diable diagnostic',
  callback = function(ev) vim.diagnostic.enable(ev.event == 'InsertLeave', { bufnr = ev.buf }) end,
})

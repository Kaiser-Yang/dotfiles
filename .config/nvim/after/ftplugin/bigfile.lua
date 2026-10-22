vim.b.color = false
vim.b.flash = false
local bufnr = vim.api.nvim_get_current_buf()
for _, client in pairs(vim.lsp.get_clients({ bufnr = bufnr })) do
  vim.lsp.buf_detach_client(bufnr, client.id)
end

local u = require('utils')
u.gh('HiPhish/rainbow-delimiters.nvim')

local rainbow = require('rainbow-delimiters')
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= '' and not rainbow.is_enabled(buf) then
    rainbow.enable(buf)
  end
end

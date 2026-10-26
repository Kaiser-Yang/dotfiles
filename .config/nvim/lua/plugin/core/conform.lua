local u = require('utils')
u.gh('stevearc/conform.nvim')

require('conform').setup({
  notify_no_formatters = false,
  formatters_by_ft = {
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    css = { 'prettier' },
    go = { 'goimports' },
    html = { 'prettier' },
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    json = { 'prettier' },
    jsonc = { 'prettier' },
    less = { 'prettier' },
    lua = { 'stylua' },
    markdown = { 'prettier' },
    python = { 'isort', 'black' },
    scss = { 'prettier' },
    sh = { 'shfmt' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    yaml = { 'prettier' },
    zsh = { 'shfmt' },
  },
  default_format_opts = { lsp_format = 'fallback' },
})
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

local autocmd_group = vim.api.nvim_create_augroup('LightBoatConform', { clear = true })
return {
  'stevearc/conform.nvim',
  dependencies = 'mason-org/mason.nvim',
  event = { 'LspAttach', 'BufWritePre' },
  opts = {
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
  },
  config = function(_, opts)
    local u = require('utils')
    require('conform').setup(opts)
    local function set_formatexpr() vim.o.formatexpr = "v:lua.require'conform'.formatexpr()" end
    set_formatexpr()
    vim.api.nvim_create_autocmd('LspAttach', {
      desc = 'Set Conform formatexpr on LSP attach',
      group = autocmd_group,
      callback = set_formatexpr,
    })
    vim.api.nvim_create_autocmd('BufWritePre', {
      desc = 'Format on save',
      group = autocmd_group,
      callback = function(ev)
        if not u.enabled('conform') then return end
        require('handler').format({ bufnr = ev.buf, async = false })
      end,
    })
  end,
}

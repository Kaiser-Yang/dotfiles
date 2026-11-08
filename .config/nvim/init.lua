vim.loader.enable()
--- @type number?
vim.g.big_file_limit = 3 * 1024 * 1024 -- 3 MB
--- @type string[]
vim.g.winfixbuf_filetypes = { 'dap-view', 'CompetiTest' }
vim.g.treesitter_ensure_installed = {
  'bash',
  'cpp',
  'diff',
  'gitattributes',
  'gitcommit',
  'gitignore',
  'git_config',
  'git_rebase',
  'go',
  'json',
  'python',
  'zsh',
}
--- @type string[]
vim.g.mason_ensure_installed = {
  -- LSP
  'bash-language-server',
  'clangd',
  'gopls',
  'json-lsp',
  'lua-language-server',
  'pyright',
  'thriftls',
  'typescript-language-server',
  -- Formatters
  'black',
  'clang-format',
  'goimports',
  'isort',
  'prettier',
  'shfmt',
  'stylua',
  -- Debuggers
  'codelldb',
  'delve',
}
vim.filetype.add({
  extension = {
    gotmpl = 'gotmpl',
    gotmplhtml = 'gotmplhtml',
  },
  pattern = {
    ['.*'] = {
      function(path, buf)
        if not path or not buf or vim.bo[buf].filetype == 'bigfile' then return end
        if path ~= vim.fs.normalize(vim.api.nvim_buf_get_name(buf)) then return end
        if not require('utils').buffer.big(buf) then return end
        vim.schedule(function() vim.bo[buf].syntax = vim.filetype.match({ buf = buf }) or '' end)
        return 'bigfile'
      end,
    },
  },
})
vim.treesitter.language.register('html', 'gotmplhtml')
require('vim._core.ui2').enable({ msg = { targets = 'msg' } })
require('config')
require('plugin')

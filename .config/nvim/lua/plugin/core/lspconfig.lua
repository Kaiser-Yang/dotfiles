return {
  'neovim/nvim-lspconfig',
  dependencies = { 'mason-org/mason.nvim', 'MunifTanjim/nui.nvim' },
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local u = require('utils')
    vim.lsp.config('*', {
      capabilities = vim.tbl_deep_extend('force', {
        textDocument = {
          completion = {
            completionItem = {
              snippetSupport = true,
              commitCharactersSupport = false, -- TODO:
              documentationFormat = { 'markdown', 'plaintext' },
              deprecatedSupport = true,
              preselectSupport = false, -- TODO:
              tagSupport = { valueSet = { 1 } }, -- deprecated
              insertReplaceSupport = true, -- TODO:
              resolveSupport = {
                properties = {
                  'documentation',
                  'detail',
                  'additionalTextEdits',
                  'command',
                  'data',
                  -- TODO: support more properties? should test if it improves latency
                },
              },
              insertTextModeSupport = {
                -- TODO: support adjustIndentation
                valueSet = { 1 }, -- asIs
              },
              labelDetailsSupport = true,
            },
            completionList = {
              itemDefaults = {
                'commitCharacters',
                'editRange',
                'insertTextFormat',
                'insertTextMode',
                'data',
              },
            },

            contextSupport = true,
            insertTextMode = 1, -- asIs
          },
        },
      }, vim.lsp.config['*'] and vim.lsp.config['*'].capabilities or {}),
    })

    local paths = vim.fn.glob(vim.fn.stdpath('config') .. '/after/lsp/**/*.lua', true, true)
    local servers = vim.tbl_map(function(path) return vim.fn.fnamemodify(path, ':t:r') end, paths)
    if #servers == 0 then return end

    if u.plugin.has('mason.nvim', false) then
      require('mason-registry'):on(
        'package:install:success',
        vim.schedule_wrap(function(package)
          if vim.tbl_contains(package.spec.categories, 'LSP') then
            -- Retry existing buffers after a missing server finishes installing.
            vim.lsp.enable(servers)
          end
        end)
      )
    end

    vim.lsp.enable(servers)
  end,
}

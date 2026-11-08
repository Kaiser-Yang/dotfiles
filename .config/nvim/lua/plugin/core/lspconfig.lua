return {
  'neovim/nvim-lspconfig',
  dependencies = { 'mason-org/mason.nvim', 'MunifTanjim/nui.nvim' },
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local u = require('utils')
    --- @type integer
    local autocmd_group = vim.api.nvim_create_augroup('LightBoatLspConfig', { clear = true })

    vim.api.nvim_create_autocmd('LspAttach', {
      desc = 'Enable some LSP features',
      group = autocmd_group,
      callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        local highlight_enabled = client and client:supports_method('textDocument/documentHighlight', ev.buf)
        if highlight_enabled then
          vim.api.nvim_create_autocmd('CursorHold', {
            desc = 'LSP document highlight',
            group = autocmd_group,
            buffer = ev.buf,
            callback = function() require('handler.lsp_highlight').document_highlight() end,
          })
          vim.api.nvim_create_autocmd({ 'CursorMovedI', 'CursorMovedC', 'CursorMoved', 'ModeChanged', 'BufLeave' }, {
            desc = 'Clear LSP document highlight',
            group = autocmd_group,
            buffer = ev.buf,
            callback = vim.lsp.buf.clear_references,
          })
        end
        vim.api.nvim_create_autocmd('LspDetach', {
          desc = 'Clear LSP auto commands',
          group = autocmd_group,
          buffer = ev.buf,
          once = true,
          callback = function(ev2)
            if highlight_enabled then
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds({ group = autocmd_group, buffer = ev2.buf })
            end
          end,
        })
      end,
    })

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

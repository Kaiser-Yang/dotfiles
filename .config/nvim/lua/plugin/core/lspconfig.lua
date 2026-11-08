local u = require('utils')
--- @type integer
local autocmd_group = vim.api.nvim_create_augroup('LightBoatLspConfig', { clear = true })

u.gh('neovim/nvim-lspconfig')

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

-- Blink and Mason are configured before this module loads.
local paths = vim.fn.glob(vim.fn.stdpath('config') .. '/after/lsp/**/*.lua', true, true)
local servers = vim.tbl_map(function(path) return vim.fn.fnamemodify(path, ':t:r') end, paths)
if #servers == 0 then return end

if _G.loaded['mason.nvim'] then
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

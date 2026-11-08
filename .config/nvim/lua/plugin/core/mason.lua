return {
  'mason-org/mason.nvim',
  opts = { PATH = 'append' },
  config = function(_, opts)
    require('mason').setup(opts)
    local packages = vim.g.mason_ensure_installed or {}
    if #packages == 0 then return end

    local registry = require('mason-registry')
    local installed = registry.get_installed_package_names()
    packages = vim.tbl_filter(function(name) return not vim.tbl_contains(installed, name) end, packages)
    if #packages == 0 then return end

    -- Refresh asynchronously so the package list is available on the first startup.
    registry.refresh(vim.schedule_wrap(function(success)
      if not success then
        vim.notify('Failed to refresh Mason registry. See :MasonLog for details.', vim.log.levels.ERROR)
        return
      end
      for _, name in ipairs(packages) do
        local ok, package = pcall(registry.get_package, name)
        if not ok then
          vim.notify(('Mason package %q is unavailable.'):format(name), vim.log.levels.ERROR)
        elseif not package:is_installed() and not package:is_installing() then
          package:install()
        end
      end
    end))
  end,
}

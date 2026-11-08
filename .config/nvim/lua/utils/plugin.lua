local M = {}

local function plugin_info(name)
  local zpack = package.loaded.zpack
  return type(zpack) == 'table' and zpack.get_plugin(name) or nil
end

--- Ensure a registered plugin is available before running its handler.
--- @param name string
--- @param load? boolean Defaults to true; false only checks runtime availability.
--- @return boolean
function M.has(name, load)
  local plugin = plugin_info(name)
  if not plugin then return false end
  -- Config callbacks can check their own plugin while zpack is loading it.
  if plugin.status == 'loaded' or plugin.status == 'loading' then return true end
  if load == false or plugin.status ~= 'pending' or vim.fn.exists(':ZPack') ~= 2 then return false end
  vim.api.nvim_cmd({ cmd = 'ZPack', args = { 'load', name } }, {})
  plugin = plugin_info(name)
  return plugin ~= nil and (plugin.status == 'loaded' or plugin.status == 'loading')
end

--- @return string
function M.path() return vim.fn.stdpath('data') .. '/site/pack/core/opt' end

return M

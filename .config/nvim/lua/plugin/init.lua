vim.pack.add({ 'https://github.com/zuqini/zpack.nvim' }, { confirm = false })

require('zpack').setup({
  spec = { require('plugin.core'), require('plugin.optional') },
  defaults = { confirm = false, lazy = true },
})

local function limited(values, limit)
  if #values <= limit then return table.concat(values, ',') end
  local visible = vim.list_slice(values, 1, limit)
  visible[#visible + 1] = ('+%d'):format(#values - limit)
  return table.concat(visible, ',')
end

local function short_value(value, kind)
  if value == nil or value == false then return nil end
  if type(value) == 'function' then return '<fn>' end
  if type(value) == 'string' then return value end
  if type(value) ~= 'table' then return tostring(value) end
  if value.event ~= nil then return short_value(value.event, kind) end
  if kind == 'keys' and type(value[1]) == 'string' and value[2] ~= nil then return value[1] end

  local values = {}
  for _, item in ipairs(value) do
    values[#values + 1] = short_value(item, kind) or '<table>'
  end
  return #values > 0 and limited(values, 3) or '<table>'
end

local function plugin_name_from_src(state, src)
  local entry = state.spec_registry[src]
  if entry and entry.plugin and entry.plugin.spec then return entry.plugin.spec.name end
  return src:match('/([^/]+)%.git$') or src:match('/([^/]+)$') or src
end

local function trigger_reason(plugin)
  local state = require('zpack.state')
  local entry = state.spec_registry[plugin.src]
  local spec = entry and entry.merged_spec
  if not spec then return plugin.lazy and 'lazy' or 'startup' end
  if entry.cond_result == false then return 'cond=false' end

  local parts = {}
  if not plugin.lazy then
    parts[#parts + 1] = spec.lazy == false and 'startup(lazy=false)' or 'startup'
  end
  for _, kind in ipairs({ 'event', 'ft', 'cmd', 'keys' }) do
    local value = short_value(spec[kind], kind)
    if value then parts[#parts + 1] = kind .. '=' .. value end
  end
  if spec.cond ~= nil then
    parts[#parts + 1] = type(spec.cond) == 'function' and 'cond=<fn>' or 'cond'
  end

  local parents = {}
  for parent_src in pairs(state.reverse_dependency_graph[plugin.src] or {}) do
    parents[#parents + 1] = plugin_name_from_src(state, parent_src)
  end
  table.sort(parents)
  if #parents > 0 then parts[#parts + 1] = 'dep-of=' .. limited(parents, 2) end

  return #parts > 0 and table.concat(parts, '; ') or (plugin.lazy and 'module/manual' or 'startup')
end

vim.api.nvim_create_user_command('PluginStatus', function()
  local plugins = require('zpack').get_plugins()
  local status_order = { loaded = 1, loading = 2, pending = 3, installing = 4, disabled = 5 }
  table.sort(plugins, function(a, b)
    local a_order, b_order = status_order[a.status] or 99, status_order[b.status] or 99
    if a_order ~= b_order then return a_order < b_order end
    return a.name < b.name
  end)

  local lines = {
    string.format('%-34s %-10s %-5s %s', 'Plugin', 'Status', 'Lazy', 'Trigger'),
  }
  for _, plugin in ipairs(plugins) do
    lines[#lines + 1] = string.format(
      '%-34s %-10s %-5s %s',
      plugin.name,
      plugin.status,
      plugin.lazy and 'yes' or 'no',
      trigger_reason(plugin)
    )
  end
  vim.api.nvim_echo({ { table.concat(lines, '\n') } }, true, {})
end, { desc = 'Show zpack plugin status, with loaded plugins first' })

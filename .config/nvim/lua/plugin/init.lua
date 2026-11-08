--- @type table<string, boolean>
_G.loaded = {}
local u = require('utils')
local autocmd_group = vim.api.nvim_create_augroup('LightBoatPlugin', { clear = true })

vim.api.nvim_create_autocmd('PackChanged', {
  desc = 'Build plugins when changed',
  group = autocmd_group,
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name ~= 'nvim-treesitter' or kind == 'update' then
      if not ev.data.active then vim.cmd.packadd(name) end
      u.build_plugin(name)
    end
  end,
})

local function pack_command_handler(method, args)
  local plugins = {}
  if args.args and args.args ~= '' then
    plugins = vim.split(args.args, '%s+', { trimempty = true })
  else
    plugins = vim.tbl_keys(_G.loaded)
  end
  local opts = args.bang and { force = true } or {}
  if method == 'update' then
    vim.pack.update(plugins, opts)
  elseif method == 'del' then
    vim.pack.del(plugins, opts)
  end
end

local function pack_complete(_, CmdLine)
  local all_plugins = vim.tbl_keys(_G.loaded)
  local used = {}
  local after_cmd = CmdLine:gsub('^%S+%s*', '')
  for _, token in ipairs(vim.split(after_cmd, '%s+', { trimempty = true })) do
    used[token] = true
  end
  local candidates = {}
  for _, plugin in ipairs(all_plugins) do
    if not used[plugin] then table.insert(candidates, plugin) end
  end
  return candidates
end

local command = {
  BuildPlugin = {
    callback = function(args)
      local list = nil
      if args.args ~= '' then
        list = vim.split(args.args, '%s+', { trimempty = true })
        if #list == 0 then list = nil end
      end
      u.build_plugin(list)
    end,
    opts = {
      nargs = '?',
      bar = true,
      complete = function(_, CmdLine, CursorPos)
        local items = u.builders()
        local used = {}
        for _, token in ipairs(vim.split(CmdLine:sub(1, CursorPos), '%s+', { trimempty = true })) do
          used[token] = true
        end
        return vim.tbl_filter(function(item) return not used[item] end, items)
      end,
    },
  },
  -- INFO:
  -- This should be removed in nvim-0.13
  PackUpdate = {
    callback = function(args) pack_command_handler('update', args) end,
    opts = { nargs = '*', bang = true, bar = true, complete = pack_complete },
  },
  -- INFO:
  -- This should be removed in nvim-0.13
  PackDel = {
    callback = function(args) pack_command_handler('del', args) end,
    opts = { nargs = '*', bang = true, bar = true, complete = pack_complete },
  },
}
for name, c in pairs(command) do
  vim.api.nvim_create_user_command(name, c.callback, c.opts)
end

require('plugin.core')
require('plugin.optional')

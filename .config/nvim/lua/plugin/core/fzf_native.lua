return {
  'nvim-telescope/telescope-fzf-native.nvim',
  build = 'make',
  config = function(plugin)
    -- A parent can request fzf before the scheduled install build finishes.
    if vim.uv.fs_stat(plugin.path .. '/build/libfzf.so') then return end
    local result = vim.system({ 'make' }, { cwd = plugin.path }):wait()
    assert(result.code == 0, result.stderr)
  end,
}

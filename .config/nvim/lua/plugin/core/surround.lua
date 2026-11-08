vim.g.nvim_surround_no_mappings = true
return {
  'kylechui/nvim-surround',
  opts = {
    surrounds = {
      -- Make 'cs>>' behavior like 'cs<>'
      [')'] = { change = { target = '^(. ?)().-( ?.)()$' } },
      ['}'] = { change = { target = '^(. ?)().-( ?.)()$' } },
      ['>'] = { change = { target = '^(. ?)().-( ?.)()$' } },
      [']'] = { change = { target = '^(. ?)().-( ?.)()$' } },
    },
    aliases = {
      a = '>', -- angle
      b = ')',
      B = '}',
      r = ']',
      q = { '`', '"', "'" },
      s = { '}', ']', ')', '>' },
    },
    move_cursor = 'sticky',
  },
}

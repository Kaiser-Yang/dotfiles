return {
  'xeluxee/competitest.nvim',
  cond = vim.fn.expand('%:p'):match('OJProblems') ~= nil,
  dependencies = {
    'MunifTanjim/nui.nvim',
  },
  opts = {
    testcases_input_file_format = '$(FNOEXT)_$(TCNUM).in',
    testcases_output_file_format = '$(FNOEXT)_$(TCNUM).out',
    compile_command = {
      cpp = { exec = 'g++', args = { '-g', '-Wall', '$(FNAME)', '-o', '$(FNOEXT).out', '-std=c++23' } },
    },
    run_command = { cpp = { exec = './$(FNOEXT).out' } },
    picker_ui = {
      mappings = {
        focus_next = 'j',
        focus_prev = 'k',
        close = 'q',
        submit = '<cr>',
      },
    },
    editor_ui = {
      normal_mode_mappings = {
        switch_window = {},
        save_and_close = '<m-cr>',
        cancel = 'q',
      },
      insert_mode_mappings = {
        switch_window = {},
        save_and_close = '<m-cr>',
        cancel = '<c-c>',
      },
    },
    runner_ui = {
      interface = 'split',
      mappings = {
        run_again = 'r',
        run_all_again = 'R',
        kill = '<c-c>',
        kill_all = {},
        view_input = {},
        view_output = {},
        view_stdout = {},
        view_stderr = {},
        toggle_diff = 'd',
        close = 'q',
      },
    },
    template_file = { cpp = vim.fn.stdpath('config') .. '/cpp/template.cpp' },
    evaluate_template_modifiers = true,
    received_problems_path = function(task, file_ext)
      local sub_dir
      local filename = 'unknown'
      if task.url:find('codeforces') then
        sub_dir = 'CodeForces'
        ---@diagnostic disable-next-line: unbalanced-assignments
        local number, letter = task.url:match('/problemset/problem/(%d+)/([A-Z]+)')
          or task.url:match('/contest/(%d+)/problem/([A-Z]+)')
        if number and letter then filename = number .. letter end
      elseif task.url:find('luogu') then
        sub_dir = 'Luogu'
        local id = task.url:match('/problem/([A-Za-z0-9]+)')
        if id then filename = id end
      elseif task.url:find('uva') then
        sub_dir = 'UVa'
        local id = task.url:match('UVA%-?(%d+)')
        if id then filename = id end
      else
        sub_dir = 'Other'
      end

      return vim.fn.getcwd() .. '/' .. sub_dir .. '/' .. filename .. '.' .. file_ext
    end,
  },
  config = function(_, opts)
    require('competitest').setup(opts)
    local autocmd_group = vim.api.nvim_create_augroup('LightBoatCompetiTest', { clear = true })
    vim.api.nvim_create_autocmd('BufWinEnter', {
      desc = 'Set winbar for competitest windows',
      group = autocmd_group,
      callback = function(ev)
        if vim.bo[ev.buf].filetype ~= 'CompetiTest' then return end
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if
            vim.api.nvim_win_is_valid(win)
            and vim.api.nvim_win_get_buf(win) == ev.buf
            and vim.api.nvim_win_get_config(win).relative == ''
          then
            vim.wo[win][0].signcolumn = 'no'
            vim.wo[win][0].statuscolumn = '%l '
            -- NOTE: we must schedule here to make sure the "competitest_title" is set
            vim.schedule(function()
              if not vim.api.nvim_win_is_valid(win) then return end
              vim.wo[win][0].winbar = table.concat({
                '%#WinBarNC#',
                '%=',
                '%#lualine_a_normal#',
                vim.b[ev.buf].competitest_title or 'CompetiTest',
                '%#WinBarNC#',
                '%=',
                '%*',
              })
            end)
          end
        end
      end,
    })
  end,
}

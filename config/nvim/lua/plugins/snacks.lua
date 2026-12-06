return {
  { 'folke/snacks.nvim',
    lazy = false,
    priority = 1000,
    ---@type snacks.Config
    opts = {
      bigfile  = { enabled = true },
      image    = { enabled = true },
      indent   = {
        enabled = true,
        animate = { enabled = false },
      },
      input    = { enabled = true },
      notifier = { enabled = true },
      picker   = {
        enabled = true,
        sources = {
          files = { hidden = true, follow = true },
          grep  = { hidden = true },
        },
      },
      scope    = { enabled = true },
      statuscolumn = { enabled = true },
      words    = { enabled = true },
    },
    keys = {
      { '<Leader>gb', function() Snacks.gitbrowse() end, mode = { 'n', 'x' }, desc = 'Git browse' },
      { '<Leader>gy', function()
          Snacks.gitbrowse({ what = 'permalink', open = function(url) vim.fn.setreg('+', url) end, notify = false })
          vim.notify('Copied permalink')
        end, mode = { 'n', 'x' }, desc = 'Git copy permalink' },
      { ']r', function() Snacks.words.jump(vim.v.count1) end,  mode = { 'n', 't' }, desc = 'Next reference' },
      { '[r', function() Snacks.words.jump(-vim.v.count1) end, mode = { 'n', 't' }, desc = 'Prev reference' },
      { '<C-/>', function() Snacks.terminal() end, mode = { 'n', 't' }, desc = 'Toggle terminal' },
      { '<C-_>', function() Snacks.terminal() end, mode = { 'n', 't' }, desc = 'which_key_ignore' },
      { '<Leader>.', function() Snacks.scratch() end,        desc = 'Toggle scratch buffer' },
      { '<Leader>S', function() Snacks.scratch.select() end, desc = 'Select scratch buffer' },
      { '<Leader>n',  function() Snacks.notifier.show_history() end, desc = 'Notification history' },
      { '<Leader>un', function() Snacks.notifier.hide() end,         desc = 'Dismiss notifications' },
      { '<Leader>z', function() Snacks.zen() end,      desc = 'Zen mode' },

      { '<Leader><Space>', function() Snacks.picker.smart() end,           desc = 'Smart find files' },
      { '<Leader>,',       function() Snacks.picker.buffers() end,         desc = 'Buffers' },
      { '<Leader>/',       function() Snacks.picker.grep() end,            desc = 'Grep' },
      { '<Leader>:',       function() Snacks.picker.command_history() end, desc = 'Command history' },

      { '<Leader>ff', function() Snacks.picker.files() end,     desc = 'Find files' },
      { '<Leader>fb', function() Snacks.picker.buffers() end,   desc = 'Buffers' },
      { '<Leader>fc', function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end, desc = 'Find config file' },
      { '<Leader>fg', function() Snacks.picker.git_files() end, desc = 'Find git files' },
      { '<Leader>fr', function() Snacks.picker.recent() end,    desc = 'Recent files' },

      { '<Leader>sg', function() Snacks.picker.grep() end,                  desc = 'Grep' },
      { '<Leader>sw', function() Snacks.picker.grep_word() end, mode = { 'n', 'x' }, desc = 'Grep word or selection' },
      { '<Leader>sb', function() Snacks.picker.lines() end,                 desc = 'Buffer lines' },
      { '<Leader>sh', function() Snacks.picker.help() end,                  desc = 'Help pages' },
      { '<Leader>ss', function() Snacks.picker.lsp_symbols() end,           desc = 'LSP symbols' },
      { '<Leader>sS', function() Snacks.picker.lsp_workspace_symbols() end, desc = 'LSP workspace symbols' },

      { 'gd',  function() Snacks.picker.lsp_definitions() end,      desc = 'Goto definition' },
      { 'gD',  function() Snacks.picker.lsp_declarations() end,     desc = 'Goto declaration' },
      { 'grr', function() Snacks.picker.lsp_references() end,       desc = 'References' },
      { 'gri', function() Snacks.picker.lsp_implementations() end,  desc = 'Goto implementation' },
      { 'grt', function() Snacks.picker.lsp_type_definitions() end, desc = 'Goto type definition' },
      { '<Leader>Z', function() Snacks.zen.zoom() end, desc = 'Zoom window' },
    },
  },
}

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
      { '<Leader>Z', function() Snacks.zen.zoom() end, desc = 'Zoom window' },
    },
  },
}

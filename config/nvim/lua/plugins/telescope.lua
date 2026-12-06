return {
  { 'nvim-telescope/telescope.nvim', version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    -- Trialing the snacks picker; keymaps removed, :Telescope still works.
    cmd = 'Telescope',
    config = function()
      local telescope = require('telescope')

      telescope.setup({
        defaults = {
          vimgrep_arguments = {
            'rg',
            '--color=never',
            '--no-heading',
            '--with-filename',
            '--line-number',
            '--column',
            '--smart-case',
            '--hidden',
            '--glob=!.git',
          },
        },
      })

      telescope.load_extension('fzf')
    end,
  },
}

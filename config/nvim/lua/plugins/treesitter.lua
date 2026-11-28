return {
  { 'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install({
        'bash',
        'go',
        'hcl',
        'html',
        'lua',
        'markdown',
        'markdown_inline',
        'python',
        'rust',
        'terraform',
        'toml',
        'yaml',
      })

      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          -- Fails when no parser is installed for the filetype.
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}

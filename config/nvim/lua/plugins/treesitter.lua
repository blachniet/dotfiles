return {
  { 'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    opts = {
      parsers = {
        'bash',
        'cpp',
        'css',
        'csv',
        'diff',
        'dockerfile',
        'editorconfig',
        'fish',
        'git_config',
        'git_rebase',
        'gitattributes',
        'gitcommit',
        'gitignore',
        'go',
        'gomod',
        'gosum',
        'gotmpl',
        'gowork',
        'gpg',
        'hcl',
        'helm',
        'html',
        'javascript',
        'jq',
        'json',
        'lua',
        'luadoc',
        'make',
        'markdown',
        'markdown_inline',
        'mermaid',
        'nginx',
        'powershell',
        'python',
        'regex',
        'rust',
        'sql',
        'ssh_config',
        'tera',
        'terraform',
        'toml',
        'typescript',
        'vim',
        'vimdoc',
        'xml',
        'yaml',
        'zig',
        'zsh',
      },
    },
    config = function(_, opts)
      require('nvim-treesitter').install(opts.parsers)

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

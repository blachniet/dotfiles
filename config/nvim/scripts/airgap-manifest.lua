#!/usr/bin/env -S nvim -l
-- Prints a JSON manifest of every git repo and download this Neovim config needs.
-- Usage: ~/.config/nvim/scripts/airgap-manifest.lua > manifest.json
-- Exits 1, after printing the manifest, when anything could not be resolved.

local config_dir = vim.fn.stdpath('config')
local missing = {}

-- Otherwise init.lua's bootstrap clones lazy.nvim, or waits on stdin if that fails.
if not vim.uv.fs_stat(vim.fn.stdpath('data') .. '/lazy/lazy.nvim') then
  io.stderr:write('airgap-manifest: lazy.nvim is not installed; start nvim once first\n')
  os.exit(1)
end

-- lazy's real setup would install missing plugins, run builds, rewrite the
-- lockfile, and load plugin configs (which download parsers and binaries).
-- Capture its options instead and resolve the specs with lazy's own parser.
local lazy_opts
package.preload['lazy'] = function()
  return {
    setup = function(spec, opts)
      if type(spec) == 'table' and spec.spec then
        lazy_opts = spec
      else
        lazy_opts = opts or {}
        lazy_opts.spec = spec
      end
    end,
  }
end
vim.cmd.source(config_dir .. '/init.lua')
assert(lazy_opts, 'init.lua did not call lazy.setup')

local Config = require('lazy.core.config')
local Plugin = require('lazy.core.plugin')
Config.setup(lazy_opts)
Plugin.load()

local function git(dir, ...)
  -- --no-optional-locks stops `git status` from refreshing .git/index.
  local out = vim.system({ 'git', '--no-optional-locks', '-C', dir, ... }, { text = true }):wait()
  return out.code == 0 and vim.trim(out.stdout) or nil
end

local lock = vim.json.decode(table.concat(vim.fn.readfile(Config.options.lockfile), '\n'))
local init_lua = table.concat(vim.fn.readfile(config_dir .. '/init.lua'), '\n')

local names = vim.tbl_keys(Config.plugins)
table.sort(names)

local repos = {}
for _, name in ipairs(names) do
  local plugin = Config.plugins[name]
  local locked = lock[name]
  if not plugin.url then
    table.insert(missing, name .. ': local plugin with no git url')
  elseif not locked then
    table.insert(missing, name .. ': no lazy-lock.json entry')
  else
    local repo = { name = name, url = plugin.url, branch = locked.branch, commit = locked.commit, tags = {} }
    -- Parser revisions, blink triples, and vim-go modules are read from the checkout.
    local head = git(plugin.dir, 'rev-parse', 'HEAD')
    if not head then
      table.insert(missing, name .. ': not installed at ' .. plugin.dir)
    elseif head ~= locked.commit then
      table.insert(missing, name .. ': checkout ' .. head .. ' differs from locked commit; run :Lazy restore')
    elseif git(plugin.dir, 'status', '--porcelain', '--untracked-files=no') ~= '' then
      table.insert(missing, name .. ': checkout has uncommitted changes')
    end
    local refs = head and git(plugin.dir, 'for-each-ref', '--points-at', locked.commit, '--format=%(refname:lstrip=2) %(objecttype) %(objectname)', 'refs/tags')
    if head and not refs then
      table.insert(missing, name .. ': could not list tags in ' .. plugin.dir)
    elseif refs then
      for line in refs:gmatch('[^\n]+') do
        local tag, kind, object = line:match('^(%S+) (%S+) (%S+)$')
        if not tag then
          table.insert(missing, name .. ': could not parse tag line: ' .. line)
        else
          local annotated = kind == 'tag'
          table.insert(repo.tags, { name = tag, annotated = annotated, tag_object = annotated and object or nil })
        end
      end
    end
    if name == 'lazy.nvim' then
      -- init.lua clones this ref before lazy can restore the locked commit.
      repo.bootstrap_ref = init_lua:match('%-%-branch=([%w%._%-]+)')
    end
    table.insert(repos, repo)
  end
end

local downloads = {}

local blink = Config.plugins['blink.cmp']
if blink then
  local fuzzy = Plugin.values(blink, 'opts', false).fuzzy or {}
  local prebuilt = fuzzy.prebuilt_binaries or {}
  if fuzzy.implementation ~= 'lua' and prebuilt.download ~= false then
    local tag = prebuilt.force_version
      or (lock['blink.cmp'] and git(blink.dir, 'describe', '--tags', '--exact-match', lock['blink.cmp'].commit))
    vim.opt.rtp:append(blink.dir)
    local ok, system = pcall(require, 'blink.cmp.fuzzy.download.system')
    if not tag then
      table.insert(missing, 'blink.cmp: locked commit has no release tag for prebuilt binaries')
    elseif not ok then
      table.insert(missing, 'blink.cmp: could not load platform triples: ' .. system)
    else
      local base = 'https://github.com/saghen/blink.cmp/releases/download/' .. tag .. '/'
      local targets = {
        { system.triples.mac.arm, '.dylib' },
        { system.triples.mac.x64, '.dylib' },
        { system.triples.linux.arm('gnu'), '.so' },
        { system.triples.linux.x64('gnu'), '.so' },
        { system.triples.linux.arm('musl'), '.so' },
        { system.triples.linux.x64('musl'), '.so' },
      }
      for _, target in ipairs(targets) do
        local file = target[1] .. target[2]
        table.insert(downloads, { name = 'blink.cmp fuzzy ' .. target[1], url = base .. file })
        table.insert(downloads, { name = 'blink.cmp fuzzy ' .. target[1] .. ' checksum', url = base .. file .. '.sha256' })
      end
    end
  end
end

local parsers = {}

local treesitter = Config.plugins['nvim-treesitter']
if treesitter then
  local requested = Plugin.values(treesitter, 'opts', false).parsers
  vim.opt.rtp:append(treesitter.dir)
  local ok, parser_info = pcall(require, 'nvim-treesitter.parsers')
  if not requested then
    table.insert(missing, 'nvim-treesitter: no opts.parsers list')
  elseif not ok then
    table.insert(missing, 'nvim-treesitter: could not load parser table: ' .. parser_info)
  else
    for _, lang in ipairs(requested) do
      if not parser_info[lang] and not vim.list_contains(require('nvim-treesitter.config').tiers, lang) then
        table.insert(missing, 'nvim-treesitter: unknown parser ' .. lang)
      end
    end
    -- Same expansion install() uses: tiers, `requires` dependencies, and no tier 4.
    local langs = require('nvim-treesitter.config').norm_languages(requested, { unsupported = true })
    table.sort(langs)
    local by_source = {}
    for _, lang in ipairs(langs) do
      local info = parser_info[lang].install_info
      -- No install_info means queries only (e.g. html_tags), which ship with nvim-treesitter.
      if info and info.path then
        table.insert(missing, 'nvim-treesitter: ' .. lang .. ' builds from local path ' .. info.path)
      elseif info then
        local url = info.url:gsub('%.git$', '')
        local revision = info.revision or info.branch or 'main'
        local key = url .. '@' .. revision
        if by_source[key] then
          table.insert(by_source[key].languages, lang)
        else
          by_source[key] = {
            languages = { lang },
            url = url .. '.git',
            revision = revision,
            -- nvim-treesitter downloads this with curl rather than cloning the repo.
            tarball = string.format('%s/archive/%s.tar.gz', url, revision),
          }
          table.insert(parsers, by_source[key])
        end
      end
    end
  end
end

local builds = {}
for _, name in ipairs(names) do
  local build = Config.plugins[name].build
  if build then
    local steps = type(build) == 'table' and build or { build }
    for _, step in ipairs(steps) do
      table.insert(builds, { name = name, build = type(step) == 'string' and step or '<lua function>' })
    end
  end
end

local go_modules = {}
local vim_go = Config.plugins['vim-go']
if vim_go and vim_go.build then
  local ok, go_vim = pcall(vim.fn.readfile, vim_go.dir .. '/plugin/go.vim')
  if ok then
    for _, line in ipairs(go_vim) do
      local module = line:match("^%s*\\%s*'[%w%-]+':%s*%['([^']+@[^']+)'")
      if module then
        table.insert(go_modules, module)
      end
    end
  end
  if #go_modules == 0 then
    table.insert(missing, 'vim-go: could not read GoUpdateBinaries modules from plugin/go.vim')
  end
end

io.stdout:write(vim.json.encode({
  repos = repos,
  downloads = downloads,
  parsers = parsers,
  builds = builds,
  go_modules = go_modules,
  missing = missing,
}), '\n')

if #missing > 0 then
  io.stderr:write('airgap-manifest: ' .. #missing .. ' unresolved item(s):\n  ' .. table.concat(missing, '\n  ') .. '\n')
  os.exit(1)
end

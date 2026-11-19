-- Global config table to be able to pass data between scripts
_G.Config = {}
Config.load = {}   -- Loading helper functions
Config.create = {} -- Creation helper functions

-- Define custom autocommand group to keep custom autocommands and helper to create them.
Config.augroup = vim.api.nvim_create_augroup('custom-config', {})
Config.create.autocmd = function(event, opts)
  opts.group = Config.augroup
  vim.api.nvim_create_autocmd(event, opts)
end

-- Both mini.nvim and snacks.nvim hold a bunch of small utility functions we can use throughout the config.
vim.pack.add({
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/folke/snacks.nvim',
})

-- Loading helpers used to organize config into fail-safe parts. Example usage:
-- - `now` - execute immediately. Use for what must be executed during startup. Like colorscheme, statusline, tabline, dashboard, etc.
-- - `later` - execute a bit later. Use for things not needed during startup.
-- - `now_if_args` - use only if needed during startup when Neovim is started like `nvim -- path/to/file`, but otherwise delaying is fine.
-- - `on_event` - execute once on a first matched event. Like "delay until first Insert mode enter": `on_event('InsertEnter', function() ... end)`.
-- - `on_filetype` - execute once on a first matched filetype. Like "delay until first Lua file": `on_filetype('lua', function() ... end)`.
-- - `on_packchanged` - execute when a package received an update.
local misc = require('mini.misc')
Config.load.now = function(f) misc.safely('now', f) end
Config.load.later = function(f) misc.safely('later', f) end
Config.load.now_if_args = vim.fn.argc(-1) > 0 and Config.load.now or Config.load.later
Config.load.on_event = function(ev, f) misc.safely('event:' .. ev, f) end
Config.load.on_filetype = function(ft, f) misc.safely('filetype:' .. ft, f) end
-- `kinds` is a subset of { 'install', 'update', 'delete' }. Register before the
-- plugin's `vim.pack.add`, or its first install fires before anyone listens.
Config.load.on_packchanged = function(plugin_name, kinds, callback, desc)
  Config.create.autocmd('PackChanged', {
    desc = desc,
    callback = function(ev)
      local name, kind = ev.data.spec.name, ev.data.kind
      if name ~= plugin_name or not vim.tbl_contains(kinds, kind) then return end
      if not ev.data.active then vim.cmd.packadd(plugin_name) end
      callback()
    end,
  })
end

-- Enhanced keymap support for filetype-specific and LSP-aware keymaps
Config.create.keymap = require('snacks').keymap.set

-- Offline mode if NVIM_OFFLINE is set (to any value). Skips anything that would
-- reach the network or a compiler beyond a plain `vim.pack.add` (e.g. treesitter
-- parser installation) — for airgapped machines deployed via `make deploy`.
Config.offline = vim.env.NVIM_OFFLINE ~= nil

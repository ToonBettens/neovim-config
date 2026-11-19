-- General ====================================================================
vim.g.mapleader = ' '
vim.cmd.filetype('plugin indent on') -- Enable all filetype plugins
vim.o.shada = "'100,<50,s10,:1000,/100,@100,h" -- Limit ShaDa file (for startup)

-- ( Clipboard ) ===============================================================
-- https://github.com/memoryInject/wsl-clipboard
local function is_wsl()
  local f = io.open("/proc/version", "rb")
  if not f then return false end
  local ok = f:read("*a"):lower():find("microsoft", 1, true) ~= nil
  f:close()
  return ok
end

vim.g.clipboard = is_wsl() and {
  name = 'wsl-clipboard',
  copy = { ['+'] = 'wcopy', ['*'] = 'wcopy' },
  paste = { ['+'] = 'wpaste', ['*'] = 'wpaste' },
  cache_enabled = true,
} or 'osc52' -- Fallback to osc52

--  ( Buffers & Persistence ) ==================================================
vim.o.switchbuf   = 'usetab' -- Use already opened buffers when switching
vim.o.undofile    = true     -- Enable persistent undo
vim.o.undolevels  = 1000     -- Undo history
vim.o.swapfile    = false    -- Disable swapfiles
vim.o.backup      = false    -- Don't store backup
vim.o.writebackup = false    -- Don't store backup (2)

--  ( Interface & Display ) ====================================================
vim.o.number         = true     -- Show line numbers
-- vim.o.relativenumber = true     -- Enable relative line numbers
vim.o.ruler          = true     -- Show ruler in statusline
vim.o.showmode       = false    -- Don't show mode in command line
vim.o.signcolumn     = 'yes:1'  -- Show signcolumn only when there is a sign to display
vim.o.textwidth      = 0        -- Disable maximum textwidth
vim.o.colorcolumn    = '+1'     -- Show colorcolumn after 'textwidth'
vim.o.virtualedit    = 'block'  -- Allow cursor in visual block past EOL
vim.o.shortmess      = 'aOWcCF' -- Suppress some messages
vim.o.mouse          = 'a'      -- Enable mouse
vim.o.splitbelow     = true     -- Horizontal splits downwards
vim.o.splitright     = true     -- Vertical splits to the right
vim.o.splitkeep      = 'screen' -- Reduce scroll during window split
vim.o.scrolloff      = 10       -- Keep context above/below cursor
vim.o.sidescrolloff  = 10       -- Keep context left/right of cursor
vim.o.winborder      = 'single' -- Use border in floating windows
vim.o.pumblend       = 10       -- Make builtin completion menus slightly transparent
vim.o.pumheight      = 10       -- Vertically limit popup menu height
vim.o.fillchars      = 'eob: '  -- Don't show '~' outside of buffer

--  ( Text Layout ) ============================================================
vim.o.wrap           = false      -- No soft wrap
vim.o.linebreak      = true       -- Break on 'breakat' chars when wrapping
vim.o.breakindent    = true       -- Preserve indent when wrapping
vim.o.breakindentopt = 'list:-1'  -- Extra padding for wrapped list items
vim.o.list           = true       -- Show helpful character indicators
vim.o.listchars      = 'extends:…,nbsp:␣,precedes:…,tab:→ ,trail:·' -- List symbols

--  ( Indentation ) ============================================================
vim.o.expandtab   = true -- Use spaces instead of tabs
vim.o.shiftwidth  = 2    -- Spaces per indent
vim.o.tabstop     = 2    -- Spaces per tab
vim.o.smartindent = true -- Smarter indenting
vim.o.autoindent  = true -- Continue indent on new line

-- Don't auto-wrap comments and don't insert comment leader after hitting 'o'.
-- Do on `FileType` to always override these changes from filetype plugins.
Config.create.autocmd('FileType', {
  callback = function() vim.cmd.setlocal('formatoptions-=c formatoptions-=o') end,
  desc = "Proper 'formatoptions'",
})

--  ( Navigation, Search & Substitute ) ========================================
vim.o.ignorecase = true    -- Ignore case in search patterns
vim.o.smartcase  = true    -- Don't ignore case if search has capitals
vim.o.incsearch  = true    -- Show matches while typing
vim.o.infercase  = true    -- Infer case in built-in completion
vim.o.inccommand = 'split' -- Show preview for substitute (:s) operations
vim.o.hlsearch   = false   -- Don't highlight search results

--  ( Completion ) =============================================================
-- No 'b': scanning every loaded buffer makes generated files (package-lock.json
-- and friends, full of base64 integrity hashes) into completion candidates, and
-- 'fuzzy' below lets an 86-char hash match a two-letter prefix. 'w' still covers
-- every buffer actually visible in a window.
vim.o.complete        = '.,w,kspell'                    -- Use fewer sources
vim.o.completeopt     = 'menuone,noselect,fuzzy,nosort' -- Use custom behaviour
vim.o.completetimeout = 100                             -- Limit sources delay

--  ( Spelling ) ===============================================================
vim.o.spelllang    = 'en_gb' -- Define spelling dictionaries
vim.o.spelloptions = 'camel' -- Treat parts of camelCase words as separate words

--  ( Folds ) ==================================================================
vim.o.foldmethod  = 'indent' -- Set 'indent' folding method
vim.o.foldlevel   = 99       -- Folds are open unless manually closed
vim.o.foldnestmax = 10       -- Create folds only for some number of nested levels
vim.o.foldtext    = ''       -- Use underlying text with its highlighting

-- `:diffthis` forces window-local 'foldlevel' to 0, overriding the global 99
-- above, so every unchanged region of a diff opens collapsed. Put it back
-- whenever a window enters diff mode -- `:diffsplit`, `:diffthis`, `<leader>gd`.
-- 'foldlevel' rather than 'nofoldenable' so `zM`/`zc` still work on demand.
Config.create.autocmd('OptionSet', {
  pattern = 'diff',
  desc = 'Keep folds open in diff mode',
  callback = function()
    if vim.v.option_new then vim.wo.foldlevel = 99 end
  end,
})

-- Diagnostics ================================================================
local diagnostic_opts = {
  signs = { priority = 9999, severity = { min = 'HINT', max = 'ERROR' } },
  underline = false,
  virtual_lines = false,
  virtual_text = {
    current_line = true,
    severity = { min = 'ERROR', max = 'ERROR' },
  },
  update_in_insert = false,
  severity_sort = true, -- most severe diagnostic on a line takes visual priority
}

-- Avoid sourcing `vim.diagnostic` on startup
Config.load.later(function() vim.diagnostic.config(diagnostic_opts) end)

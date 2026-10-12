local Load = Config.load


--  ( mini.basics ) ============================================================
Load.now(function()
  require('mini.basics').setup({
    options = {
      basic = false,                 -- no option overrides
      extra_ui = false,              -- no option overrides
      win_borders = 'auto'           -- Set window borders to match 'winborder' option
    },
    mappings = {
      basic = true,                  -- better 'jk', clipboard copy+paste, search inside, ...
      option_toggle_prefix = '',     -- No toggle mappings
      windows = true,                -- Window navigation & resizing
      move_with_alt = true           -- Insert mode movement
    },
    autocommands = {
      basic = true,                  -- highlight on yank, start Insert in terminal, ...
      relnum_in_visual_mode = false  -- 'relativenumber' only in linewise
  }
  })
end)


--  ( mini.icons ) =============================================================
Load.now(function()
  require('mini.icons').setup()
  Load.later(MiniIcons.mock_nvim_web_devicons)
  Load.later(MiniIcons.tweak_lsp_kind)
end)


--  ( mini.sessions ) ==========================================================
Load.now(function() require('mini.sessions').setup() end)


--  ( mini.starter ) ===========================================================
Load.now(function() require('mini.starter').setup() end)


--  ( mini.statusline ) ========================================================
Load.now(function() require('mini.statusline').setup() end)


--  ( mini.completion ) ========================================================
Load.now_if_args(function()
  require('mini.completion').setup({
    lsp_completion = {
      source_func = 'omnifunc',
      auto_setup = false,
    },
  })

  -- Set 'omnifunc' for LSP completion only when needed.
  Config.create.autocmd('LspAttach', {
    desc = "set 'omnifunc'",
    callback = function(ev)
      vim.bo[ev.buf].omnifunc = 'v:lua.MiniCompletion.completefunc_lsp'
    end
  })

  -- Hide info-window when it shows "-No-info-"
  Config.create.autocmd('User', {
    pattern = { 'MiniCompletionWindowOpen', 'MiniCompletionWindowUpdate' },
    desc = 'Hide empty info on windows',
    callback = function(ev)
      if ev.data and ev.data.kind == 'info' then
        local win = ev.data.win_id
        local buf = vim.api.nvim_win_get_buf(win)
        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        if #lines == 1 and lines[1] == '-No-info-' then
          vim.api.nvim_win_close(win, true)
        end
      end
    end
  })

  -- Advertise to servers that Neovim now supports certain set of completion and signature features through 'mini.completion'.
  vim.lsp.config('*', { capabilities = MiniCompletion.get_lsp_capabilities() })
end)


--  ( mini.files ) =============================================================
Load.now_if_args(function()
  require('mini.files').setup()

  -- toggle dotfiles
  local show_dotfiles = true
  local filter_show = function(fs_entry) return true end
  local filter_hide = function(fs_entry) return not vim.startswith(fs_entry.name, '.') end
  local toggle_dotfiles = function()
    show_dotfiles = not show_dotfiles
    local new_filter = show_dotfiles and filter_show or filter_hide
    MiniFiles.refresh({ content = { filter = new_filter } })
  end

  -- set focused directory as current working directory
  local set_cwd = function()
    local path = (MiniFiles.get_fs_entry() or {}).path
    if path == nil then return vim.notify('Cursor is not on valid entry') end
    vim.fn.chdir(vim.fs.dirname(path))
  end

  -- Yank in register full path of entry under cursor
  local yank_path = function()
    local path = (MiniFiles.get_fs_entry() or {}).path
    if path == nil then return vim.notify('Cursor is not on valid entry') end
    vim.fn.setreg(vim.v.register, path)
  end

  -- Split window in target window
  local split_window = function(direction)
    local cur_target = MiniFiles.get_explorer_state().target_window
    local new_target = vim.api.nvim_win_call(cur_target, function()
      vim.cmd(direction .. ' split')
      return vim.api.nvim_get_current_win()
    end)
    MiniFiles.set_target_window(new_target)
  end

  Config.create.autocmd('User', {
    pattern = 'MiniFilesBufferCreate',
    desc = 'Setup MiniFiles custom keymaps',
    callback = function(ev)
      Config.create.keymap('n', 'g.', toggle_dotfiles, { buffer = ev.data.buf_id, desc = 'Toggle hidden files' })
      Config.create.keymap('n', 'g~', set_cwd, { buffer = ev.data.buf_id, desc = 'Set cwd' })
      Config.create.keymap('n', 'gy', yank_path, { buffer = ev.data.buf_id, desc = 'Set cwd' })
      Config.create.keymap('n', '<C-w>s', function() split_window('horizontal') end, { buffer = ev.data.buf_id, desc = 'Split horizontal' })
      Config.create.keymap('n', '<C-w>v', function() split_window('vertical') end, { buffer = ev.data.buf_id, desc = 'Split vertical' })
    end
  })

  -- default bookmarks
  Config.create.autocmd('User', {
    pattern = 'MiniFilesExplorerOpen',
    desc = 'Add bookmarks to MiniFiles',
    callback = function(ev)
      MiniFiles.set_bookmark('c', vim.fn.stdpath('config'), { desc = 'BT' })
      MiniFiles.set_bookmark('w', vim.fn.getcwd, { desc = 'Working directory' })
      MiniFiles.set_bookmark('~', '~', { desc = 'Home directory' })
    end
  })

  -- properly handle rename events with LSP's
  Config.create.autocmd('User', {
    pattern = 'MiniFilesActionRename',
    desc = 'MiniFiles renaming file',
    callback = function(ev)
      require('snacks').rename.on_rename_file(ev.data.from, ev.data.to)
    end
  })

end)


--  ( mini.misc ) ==============================================================
Load.now_if_args(function()
  require('mini.misc').setup({ make_global = { 'put', 'put_text' } })
  MiniMisc.setup_auto_root()       -- automated change of directory
  -- MiniMisc.setup_termbg_sync()  -- disabled: WezTerm doesn't answer the
  -- OSC 11 query through the WSL/conhost chain, so this always times out
  -- with a startup warning for a purely cosmetic feature.
  MiniMisc.setup_restore_cursor()  -- restore cursor position on file open
end)


--  ( mini.extra ) =============================================================
Load.later(function() require('mini.extra').setup() end)


--  ( mini.ai ) ================================================================
Load.later(function()
  local ai = require('mini.ai')
  ai.setup({
    search_method = 'cover', -- only use covering match. Don't use previous or next match.
    custom_textobjects = {
      d = MiniExtra.gen_ai_spec.number(), -- digit
      g = MiniExtra.gen_ai_spec.buffer(), -- buffer
    },
  })
end)


--  ( mini.align ) =============================================================
Load.later(function() require('mini.align').setup() end)


--  ( mini.animate ) ===========================================================
-- Load.later(function() require('mini.animate').setup() end)


--  ( mini.bracketed ) =========================================================
Load.later(function() require('mini.bracketed').setup() end)


--  ( mini.bufremove ) =========================================================
Load.later(function() require('mini.bufremove').setup() end)


--  ( mini.clue ) ==============================================================
Load.later(function()
  local MiniClue = require('mini.clue')
  MiniClue.setup({
    window = { config = { width = 40 }},
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' }, -- Leader triggers
      { mode =   'n',        keys = '\\' },       -- mini.basics
      { mode = { 'n', 'x' }, keys = '[' },        -- mini.bracketed
      { mode = { 'n', 'x' }, keys = ']' },
      { mode =   'i',        keys = '<C-x>' },    -- Built-in completion
      { mode = { 'n', 'x' }, keys = 'g' },        -- `g` key
      { mode = { 'n', 'x' }, keys = "'" },        -- Marks
      { mode = { 'n', 'x' }, keys = '`' },
      { mode = { 'n', 'x' }, keys = '"' },        -- Registers
      { mode = { 'i', 'c' }, keys = '<C-r>' },
      { mode =   'n',        keys = '<C-w>' },    -- Window commands
      { mode = { 'n', 'x' }, keys = 's' },        -- `s` key (mini.surround, etc.)
      { mode = { 'n', 'x' }, keys = 'z' },        -- `z` key
    },
    clues = {
      -- TODO: leader_group_clues,
      MiniClue.gen_clues.builtin_completion(),
      MiniClue.gen_clues.g(),
      MiniClue.gen_clues.marks(),
      MiniClue.gen_clues.registers(),
      MiniClue.gen_clues.square_brackets(),
      MiniClue.gen_clues.windows({ submode_resize = true }),
      MiniClue.gen_clues.z(),
      {
        { mode = 'n', keys = '<leader>y',  desc = '+Toggle' },
        { mode = 'n', keys = '<leader>yo', desc = '+Options' },
        { mode = 'n', keys = '<leader>s',  desc = '+Session' },
        { mode = 'n', keys = '<leader>p',  desc = '+Pick' },
        { mode = 'n', keys = '<leader>b',  desc = '+Buffer' },
        { mode = 'n', keys = '<leader>e',  desc = '+Explore' },
        { mode = 'n', keys = '<leader>g',  desc = '+Git' },
        { mode = 'n', keys = '<leader>gx', desc = '+Conflict' },
        -- No static '<leader>l' entry: it would show as a dead, white,
        -- non-expanding leaf in buffers with no LSP attached (there'd be a
        -- clue for the prefix but no real keys under it). Leaving it out lets
        -- mini.clue derive the group purely from whatever real ruff/ty
        -- keymaps exist on the buffer -- present (as "+N choices") only when
        -- there's something real underneath it.
        { mode = 'n', keys = '<leader>o',  desc = '+Other' },
      },
    },
  })
end)


--  ( mini.cmdline ) ===========================================================
Load.later(function()
  local blocked = { shellcmd = true }
  require('mini.cmdline').setup({
    autocomplete = {
      predicate = function()
        return not blocked[vim.fn.getcmdcompltype()]
      end,
    }
  })
end)


--  ( mini.colors ) ============================================================
-- Load.later(function() require('mini.colors').setup() end)


--  ( mini.comment ) ===========================================================
Load.later(function() require('mini.comment').setup() end)


--  ( mini.cursorword ) ========================================================
-- Highlight groups set colorscheme-agnostically in 200_colorscheme.lua
Load.later(function() require('mini.cursorword').setup() end)


--  ( mini.diff ) ==============================================================
Load.later(function()
  require('mini.diff').setup()
  -- mini.diff installs its default overlay highlights during `setup()`, which
  -- runs *after* 200_colorscheme.lua has already handled the startup
  -- colorscheme. Re-run those overrides so they win on the first buffer too.
  vim.api.nvim_exec_autocmds('ColorScheme', { group = Config.augroup })
end)


--  ( mini.git ) ===============================================================
Load.later(function() require('mini.git').setup() end)


--  ( mini.hipatterns ) ========================================================
Load.later(function()
  local hipatterns = require('mini.hipatterns')
  hipatterns.setup({
    highlighters = {
      todo = MiniExtra.gen_highlighter.words({ 'TODO', 'Todo', 'todo' }, 'MiniHipatternsTodo'),
      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  })
end)


--  ( mini.indentscope ) =======================================================
Load.later(function() require('mini.indentscope').setup() end)


--  ( mini.jump ) ==============================================================
Load.later(function() require('mini.jump').setup() end)


--  ( mini.jump2d ) ============================================================
-- Load.later(function() require('mini.jump2d').setup() end)


--  ( mini.keymap ) ============================================================
Load.later(function() require('mini.keymap').setup() end)


--  ( mini.map ) ===============================================================
-- Load.later(function() require('mini.map').setup() end)


--  ( mini.move ) ==============================================================
Load.later(function() require('mini.move').setup() end)


--  ( mini.operators ) =========================================================
Load.later(function() require('mini.operators').setup() end)


--  ( mini.pairs ) =============================================================
Load.later(function()
  require('mini.pairs').setup()

  -- Hook into pairs.open for custom matching logic
  local open = MiniPairs.open
  MiniPairs.open = function(pair, neigh_pattern)
    local o, c = pair:sub(1, 1), pair:sub(2, 2)
    local line = vim.api.nvim_get_current_line()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local next = line:sub(cursor[2] + 1, cursor[2] + 1)
    local before = line:sub(1, cursor[2])

    -- skip autopair when next character matches skip_next
    local skip_next = [=[[%w%%%'%[%"%.%`%$]]=]
    if next ~= "" and next:match(skip_next) then
      return o
    end

    -- skip autopair when cursor is inside treesitter string node
    local skip_ts = { 'string' }
    if #skip_ts > 0 then
      local ok, captures = pcall(vim.treesitter.get_captures_at_pos, 0, cursor[1] - 1, math.max(cursor[2] - 1, 0))
      for _, capture in ipairs(ok and captures or {}) do
        if vim.tbl_contains(skip_ts, capture.capture) then
          return o
        end
      end
    end

    -- skip autopair when next character is closing pair
    -- and there are more closing pairs than opening pairs
    if next == c and c ~= o then
      local _, count_open = line:gsub(vim.pesc(pair:sub(1, 1)), "")
      local _, count_close = line:gsub(vim.pesc(pair:sub(2, 2)), "")
      if count_close > count_open then
        return o
      end
    end
    return open(pair, neigh_pattern)
  end
end)


--  ( mini.pick ) ==============================================================
-- Load.later(function() require('mini.pick').setup() end)


--  ( mini.snippets ) ==========================================================
-- Load.later(function() require('mini.snippets').setup() end)


--  ( mini.splitjoin ) =========================================================
Load.now(function() require('mini.splitjoin').setup() end)


--  ( mini.surround ) ==========================================================
Load.now(function() require('mini.surround').setup() end)


--  ( mini.trailspace ) ========================================================
Load.later(function() require('mini.trailspace').setup() end)

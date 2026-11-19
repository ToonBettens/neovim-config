Config.load.later(function()

local map = Config.create.keymap
local map_multistep = require('mini.keymap').map_multistep
local toggle = require('snacks').toggle

--  ( General ) ================================================================

-- Saving with `<leader>w`
local save_file = function()
  if vim.api.nvim_get_option_value('buftype', { buf = 0 }) == '' then
    vim.cmd.write()
  end
end
map('n', '<leader>w', save_file, { desc = 'Write File', silent = true })

-- Disable `s` behaviour (use `cl` instead)
map({ 'n', 'x' }, 's', '<Nop>')

-- Use <Esc> to leave terminal mode
map('t', '<Esc>', '<C-\\><C-n>')

-- <Esc>:
-- * Escape to normal mode
-- * Clear the command line
-- * Stop mini.jump mode
local esc_action = function()
  vim.cmd.stopinsert()
  MiniJump.stop_jumping()
end
map('n', '<Esc>', esc_action, { desc = 'Escape everything' })

-- <Tab>:
-- * Cycle popup menu forwards
-- * Indent
map_multistep('i', '<Tab>', { 'pmenu_next', 'increase_indent' })

-- <S-Tab>:
-- * Cycle popup menu backwards
-- * Dedent
map_multistep('i', '<S-Tab>', { 'pmenu_prev', 'decrease_indent' })

-- <CR>:
-- * Accept popup menu option
-- * Newline with minipairs context (fancy when inside of empty pair)
map_multistep('i', '<CR>', { 'pmenu_accept', 'minipairs_cr' })

-- <CR>:
-- * Remove both pairs at once when removing empty pair.
map_multistep('i', '<BS>', { 'minipairs_bs' })


--  ( Toggle ) =================================================================
toggle.option('number'):map('<leader>yon')
toggle.option('relativenumber'):map('<leader>yor')
toggle.option('hlsearch'):map('<leader>yoh')
toggle.option('wrap'):map('<leader>yow')
toggle.option('textwidth', { on = 80, off = 0 }):map('<leader>yot')
toggle.option('spell'):map('<leader>yos')

toggle.new({
  name = 'Notifications',
  get = function() return Snacks.config.notifier.enabled end,
  set = function(state) Snacks.config.notifier.enabled = state end,
}):map('<leader>yn')

toggle.new({
  name = 'Mini Pairs',
  get = function() return not vim.g.minipairs_disable end,
  set = function(state) vim.g.minipairs_disable = not state end,
}):map('<leader>yp')

toggle.new({
  name = 'Diagnostics',
  get = vim.diagnostic.is_enabled,
  set = vim.diagnostic.enable,
}):map('<leader>yd')


--  ( Explore ) ================================================================
local explore_at_file = function()
  local bufname = vim.api.nvim_buf_get_name(0)
  if bufname ~= '' and vim.uv.fs_stat(bufname) then
    MiniFiles.open(bufname)
  else
    MiniFiles.open()
  end
end

map('n', '<leader>ef', explore_at_file, { desc = 'Explore Files' })
map('n', '<leader>ew', function() MiniFiles.open() end, { desc = 'Explore Working Directory' })
map('n', '<leader>ec', function() MiniFiles.open(vim.fn.stdpath('config')) end, { desc = 'Explore Configuration' })
map('n', '<leader>eh', function() MiniFiles.open(vim.env.HOME) end, { desc = 'Explore Home' })
map('n', '<leader>et', function() Snacks.explorer() end, { desc = 'Explore Tree' })


--  ( Sessions ) ===============================================================
map('n', '<leader>sn', function() vim.ui.input({ prompt = "Session name: " }, MiniSessions.write) end, { desc = 'Session New' })
map('n', '<leader>sp', function() MiniSessions.select() end, { desc = 'Session Pick' })
map('n', '<leader>sw', function() MiniSessions.write() end, { desc = 'Session Write' })
map('n', '<leader>sd', function() MiniSessions.select("delete") end, { desc = 'Session Delete' })
map('n', '<leader>sr', function() MiniSessions.restart() end, { desc = 'Session Restart' })


--  ( Picker ) =================================================================
map('n', '<leader>pf', Snacks.picker.smart, { desc = 'Pick Files' })
map('n', '<leader>pg', Snacks.picker.grep, { desc = 'Pick Grep' })
map('n', '<leader>pb', Snacks.picker.buffers, { desc = 'Pick Buffers' })
map('n', '<leader>pr', Snacks.picker.recent, { desc = 'Pick Recent' })
map('n', '<leader>pn', function() Snacks.picker.notifications({ focus = 'list' }) end, { desc = 'Pick Notifications' })
map('n', '<leader>ph', Snacks.picker.help, { desc = 'Pick Help' })
map('n', '<leader>pc', function() Snacks.picker.colorschemes({ focus = 'list' }) end, { desc = 'Pick Colorscheme' })
map('n', '<leader>pe', Snacks.picker.explorer, { desc = 'Pick Explorer' })
map('n', '<leader>pp', function() Snacks.picker() end, { desc = 'Pick Picker' })
map('n', '<leader>ps', MiniSessions.select, { desc = 'Pick Session' })

-- Diagnostics picker with live-toggleable scope (<M-b>: current buffer only,
-- <M-e>: errors only), rather than fixed at invocation time. `finder` re-runs
-- on every toggle and reads `opts.buf_only`/`opts.errors_only` fresh each
-- time, so it reflects whichever toggles are currently active.
local function diagnostics_finder(opts, ctx)
  -- `opts.origin_buf`, not `nvim_get_current_buf()`: by the time `finder`
  -- runs, focus has moved into the picker's own floating buffer, so "current
  -- buffer" would be the picker itself, not the file being diagnosed.
  local bufnr = opts.buf_only and opts.origin_buf or nil
  local severity = opts.errors_only and vim.diagnostic.severity.ERROR or nil
  local items = {}
  for _, diag in ipairs(vim.diagnostic.get(bufnr, severity and { severity = severity } or nil)) do
    local severity_name = vim.diagnostic.severity[diag.severity] or ''
    items[#items + 1] = {
      text = table.concat({ severity_name, diag.source or '', diag.message }, ' '),
      file = vim.api.nvim_buf_get_name(diag.bufnr),
      buf = diag.bufnr,
      lnum = diag.lnum,
      severity = diag.severity,
      pos = { diag.lnum + 1, diag.col },
      end_pos = diag.end_lnum and { diag.end_lnum + 1, diag.end_col } or nil,
      item = diag,
    }
  end
  return ctx.filter:filter(items)
end

map('n', '<leader>pd', function()
  Snacks.picker.diagnostics({
    finder = diagnostics_finder,
    format = 'diagnostic',
    sort = { fields = { 'severity', 'file', 'lnum' } },
    focus = 'list', -- open scrolling the list in normal mode, not typing a query
    origin_buf = vim.api.nvim_get_current_buf(),
    buf_only = false,
    errors_only = false,
    toggles = { buf_only = 'b', errors_only = 'e' },
    win = {
      input = { keys = { ['<M-b>'] = 'toggle_buf_only', ['<M-e>'] = 'toggle_errors_only' } },
      list = {
        keys = { ['<M-b>'] = 'toggle_buf_only', ['<M-e>'] = 'toggle_errors_only' },
        wo = { wrap = true },
      },
    },
    layout = { preset = 'vertical', layout = { width = 0.95, height = 0.9 } },
  })
end, { desc = 'Pick Diagnostics' })


--  ( Buffers ) ================================================================
local alternate_buffer = function()
  local alt = vim.fn.bufnr('#')
  if alt < 1 or not vim.api.nvim_buf_is_valid(alt) then
    vim.notify("No alternate buffer", vim.log.levels.WARN)
    return
  end
  vim.api.nvim_win_set_buf(0, alt)
end
map('n', '<leader>ba', alternate_buffer, { desc = 'Buffer Alternate' })
map('n', '<leader>bs', function() vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, true)) end, { desc = 'Buffer Scratch' })
map('n', '<leader>bd', MiniBufremove.delete, { desc = 'Buffer Delete' })
map('n', '<leader>bD', function() MiniBufremove.delete(0, true) end, { desc = 'Buffer Delete!' })
map('n', '<leader>bw', MiniBufremove.wipeout, { desc = 'Buffer Wipeout' })
map('n', '<leader>bW', function() MiniBufremove.wipeout(0, true) end, { desc = 'Buffer Wipeout!' })


--  ( Git ) ====================================================================
-- Helpers live in lua/config/git.lua. Staging goes through mini.diff, whose
-- reference text is the Git index, so the signcolumn shows exactly what is unstaged.
local git = require('config.git')

-- Inspect
map('n', '<leader>gg', git.picker('git_diff'), { desc = 'Git Hunks' })
map('n', '<leader>gf', git.picker('git_status'), { desc = 'Git Files' })
map('n', '<leader>gd', function() MiniDiff.toggle_overlay() end, { desc = 'Git Diff Overlay' })
map('n', '<leader>gv', git.diff_split(':0:', 'index'), { desc = 'Git Diff Split (index)' })
map('n', '<leader>gV', git.diff_split('HEAD:', 'HEAD'), { desc = 'Git Diff Split (HEAD)' })
map('n', '<leader>gp', '<Cmd>vertical Git diff<CR>', { desc = 'Git Patch' })
map({ 'n', 'x' }, '<leader>gi', function() MiniGit.show_at_cursor() end, { desc = 'Git Info at Cursor' })

-- Stage
map('n', '<leader>gs', git.do_hunks('apply', 'n'), { desc = 'Git Stage Hunk' })
map('x', '<leader>gs', git.do_hunks('apply', 'x'), { desc = 'Git Stage Selection' })
map('n', '<leader>gS', git.do_buffer('apply'), { desc = 'Git Stage Buffer' })
map('n', '<leader>ga', '<Cmd>Git add -- %<CR>', { desc = 'Git Add File' })
map('n', '<leader>gu', git.unstage_hunks('n'), { desc = 'Git Unstage Hunk' })
map('x', '<leader>gu', git.unstage_hunks('x'), { desc = 'Git Unstage Selection' })
map('n', '<leader>gU', '<Cmd>Git restore --staged -- %<CR>', { desc = 'Git Unstage File' })

-- Discard
map('n', '<leader>gr', git.do_hunks('reset', 'n'), { desc = 'Git Reset Hunk' })
map('x', '<leader>gr', git.do_hunks('reset', 'x'), { desc = 'Git Reset Selection' })
map('n', '<leader>gR', git.do_buffer('reset'), { desc = 'Git Reset Buffer' })

-- Commit
map('n', '<leader>gc', '<Cmd>vertical Git commit<CR>', { desc = 'Git Commit' })
map('n', '<leader>gC', '<Cmd>vertical Git commit --amend<CR>', { desc = 'Git Commit Amend' })

-- History
map('n', '<leader>gl', git.picker('git_log'), { desc = 'Git Log' })
map('n', '<leader>gL', git.picker('git_log_file'), { desc = 'Git Log File' })
map('n', '<leader>gB', git.picker('git_branches'), { desc = 'Git Branches' })
map('n', '<leader>gt', git.picker('git_stash'), { desc = 'Git Stash' })

-- Conflicts. `]x`/`[x` already step between conflicts (mini.bracketed), and
-- `ga` marks the current file resolved once its markers are gone.
map('n', '<leader>gxo', git.resolve_conflict('ours'),   { desc = 'Conflict Take Ours' })
map('n', '<leader>gxt', git.resolve_conflict('theirs'), { desc = 'Conflict Take Theirs' })
map('n', '<leader>gxb', git.resolve_conflict('both'),   { desc = 'Conflict Take Both' })
map('n', '<leader>gx3', git.three_way,                  { desc = 'Conflict 3-Way Split' })
map('n', '<leader>gxc', git.merge_step('continue'),     { desc = 'Conflict Continue' })
map('n', '<leader>gxa', git.merge_step('abort'),        { desc = 'Conflict Abort' })


--  ( Other ) ==================================================================
map('n', '<leader>ot', function() MiniTrailspace.trim() MiniTrailspace.trim_last_lines() end, { desc = 'Trim file' })
map('n', '<leader>oz', function() MiniMisc.zoom() end, { desc = 'Zoom' })

end)

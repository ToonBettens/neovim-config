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
map('n', '<leader>pn', Snacks.picker.notifications, { desc = 'Pick Notifications' })
map('n', '<leader>ph', Snacks.picker.help, { desc = 'Pick Help' })
map('n', '<leader>pc', Snacks.picker.colorschemes, { desc = 'Pick Colorscheme' })
map('n', '<leader>pe', Snacks.picker.explorer, { desc = 'Pick Explorer' })
map('n', '<leader>pp', function() Snacks.picker() end, { desc = 'Pick Picker' })
map('n', '<leader>ps', MiniSessions.select, { desc = 'Pick Session' })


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


--  ( Other ) ==================================================================
vim.keymap.set('n', '<leader>ot', function() MiniTrailspace.trim() MiniTrailspace.trim_last_lines() end, { desc = 'Trim file' })
vim.keymap.set('n', '<leader>oz', function() MiniMisc.zoom() end, { desc = 'Zoom' })

end)

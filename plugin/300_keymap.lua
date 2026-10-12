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
-- Staging goes through mini.diff, whose reference text is the Git index: an
-- "apply" of a hunk is literally `git apply --cached`, so the signcolumn always
-- shows exactly what is still unstaged.
local git_picker = function(source, opts)
  return function()
    Snacks.picker[source](vim.tbl_deep_extend('force', {
      focus = 'list', -- open scrolling the results, not typing a query
      -- `<Tab>`/`<C-r>` ship bound on the input window only; rebind them on the
      -- list so they work under `focus = 'list'` too.
      win = {
        list = {
          keys = {
            ['<Tab>'] = 'git_stage',
            ['<C-r>'] = { 'git_restore', nowait = true },
          },
        },
      },
    }, opts or {}))
  end
end

-- Hunk-level apply/reset against the index. In Visual mode the range comes from
-- `line('v')`/`line('.')` rather than the `'<`/`'>` marks: those still hold the
-- *previous* selection while the mapping's Lua callback runs.
local do_hunks = function(action, mode)
  return function()
    local line_start, line_end = vim.fn.line('.'), vim.fn.line('.')
    if mode == 'x' then
      line_start, line_end = vim.fn.line('v'), vim.fn.line('.')
      if line_start > line_end then line_start, line_end = line_end, line_start end
      vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    end
    -- No reference text => untracked file (or mini.diff not attached), which
    -- has no hunks to apply; `git add` is the only meaningful action there.
    local ok, err = pcall(MiniDiff.do_hunks, 0, action, { line_start = line_start, line_end = line_end })
    if not ok then
      vim.notify(tostring(err):gsub('^.-:%s*', ''), vim.log.levels.WARN)
    end
  end
end

local do_buffer = function(action)
  return function() pcall(MiniDiff.do_hunks, 0, action) end
end

-- Resolve the current buffer to a path inside a Git repository.
local git_file = function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' or vim.uv.fs_stat(path) == nil then
    vim.notify('Buffer is not a file on disk', vim.log.levels.WARN)
    return nil
  end
  local out = vim.system({ 'git', '-C', vim.fs.dirname(path), 'rev-parse', '--show-toplevel' }, { text = true }):wait()
  if out.code ~= 0 then
    vim.notify('Not inside a Git repository', vim.log.levels.WARN)
    return nil
  end
  local root = vim.trim(out.stdout)
  return root, vim.fs.relpath(root, path), path
end

-- Translate a buffer line to the line it sits at in the index. The two drift
-- apart whenever there are unstaged hunks above the cursor, so walking
-- mini.diff's hunks (whose reference text *is* the index) gives the offset.
local buf_to_ref_line = function(line)
  local data = MiniDiff.get_buf_data(0)
  if data == nil then return line end
  local ref_line = line
  for _, hunk in ipairs(data.hunks) do
    -- 'delete' hunks have `buf_count == 0` and sit *after* `buf_start`.
    local buf_last = hunk.buf_start + math.max(hunk.buf_count, 1) - 1
    if hunk.buf_count > 0 and hunk.buf_start <= line and line <= buf_last then
      -- Cursor is inside an unstaged change, which has no single index line;
      -- anchor to where that region begins in the index.
      return math.max(hunk.ref_start, 1)
    end
    if buf_last < line then ref_line = ref_line + (hunk.ref_count - hunk.buf_count) end
  end
  return math.max(ref_line, 1)
end

-- Unstage the staged hunks covering the cursor (or the Visual selection). This
-- cannot go through mini.diff like `apply`/`reset` do: its reference text is the
-- index, so a staged change is no longer a difference and has no hunk under the
-- cursor. Instead, take the matching hunks out of `git diff --cached` and
-- reverse-apply just those back out of the index.
local unstage_hunks = function(mode)
  return function()
    local line_start, line_end = vim.fn.line('.'), vim.fn.line('.')
    if mode == 'x' then
      line_start, line_end = vim.fn.line('v'), vim.fn.line('.')
      if line_start > line_end then line_start, line_end = line_end, line_start end
      vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    end
    local ref_start, ref_end = buf_to_ref_line(line_start), buf_to_ref_line(line_end)

    local root, rel = git_file()
    if root == nil then return end
    local diff = vim.system(
      { 'git', '-C', root, 'diff', '--cached', '--no-color', '--no-ext-diff', '--', rel },
      { text = true }
    ):wait()
    if diff.code ~= 0 or diff.stdout == '' then
      return vim.notify('Nothing staged for this file', vim.log.levels.WARN)
    end

    -- Split the patch into its header and one table of lines per hunk, so a
    -- subset can be reassembled into a patch of its own.
    local header, hunks, current = {}, {}, nil
    for _, line in ipairs(vim.split(diff.stdout, '\n')) do
      if line:find('^@@') then
        current = { line }
        hunks[#hunks + 1] = current
      elseif current == nil then
        header[#header + 1] = line
      elseif line:find('^[ +%-\\]') then
        current[#current + 1] = line
      end
    end

    local selected = {}
    for _, hunk in ipairs(hunks) do
      -- `@@ -old,n +new,n @@`: the '+' side is the index for a staged diff.
      local start, count = hunk[1]:match('^@@ %-%d+,?%d* %+(%d+),?(%d*) @@')
      start = tonumber(start)
      count = tonumber(count) or 1
      if start ~= nil and start <= ref_end and ref_start <= start + math.max(count, 1) - 1 then
        vim.list_extend(selected, hunk)
      end
    end
    if #selected == 0 then return vim.notify('No staged hunk at cursor', vim.log.levels.WARN) end

    local patch = table.concat(header, '\n') .. '\n' .. table.concat(selected, '\n') .. '\n'
    local applied = vim.system(
      { 'git', '-C', root, 'apply', '--cached', '--reverse', '-' },
      { stdin = patch, text = true }
    ):wait()
    if applied.code ~= 0 then
      vim.notify('Unstage failed: ' .. vim.trim(applied.stderr), vim.log.levels.WARN)
    end
  end
end

-- Vertical diff split of the current file against a Git revision. The right
-- window stays the real, editable buffer and the left is a read-only scratch
-- holding the revision's content, so `]c`/`[c`, `do` and `dp` all behave as in
-- plain `:diffsplit` -- unlike mini.diff's overlay, which is virtual text.
local diff_split_close = function()
  local label
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.b[buf].git_diff_split ~= nil then
      label = vim.b[buf].git_diff_split
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
  return label
end

-- Read one Git object's content as lines. `quiet` is for objects that are
-- legitimately absent, like the merge base of an add/add conflict.
local read_object = function(root, object, label, quiet)
  local show = vim.system({ 'git', '-C', root, 'show', object }, { text = true }):wait()
  if show.code ~= 0 then
    if not quiet then vim.notify(('No %s version of this file'):format(label), vim.log.levels.WARN) end
    return nil
  end
  local lines = vim.split(show.stdout, '\n')
  if lines[#lines] == '' then lines[#lines] = nil end -- trailing newline, not a line
  return lines
end

-- Turn the current (freshly split) window into a read-only pane holding `lines`.
local make_scratch = function(lines, label, filetype, path)
  local scratch = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(scratch, 0, -1, false, lines)
  vim.bo[scratch].buftype = 'nofile'
  vim.bo[scratch].bufhidden = 'wipe'
  vim.bo[scratch].swapfile = false
  vim.bo[scratch].filetype = filetype
  vim.bo[scratch].modifiable = false
  vim.b[scratch].git_diff_split = label
  vim.b[scratch].minidiff_disable = true -- no signs against the index for the index
  pcall(vim.api.nvim_buf_set_name, scratch, ('%s [%s]'):format(vim.fs.basename(path), label))

  Config.create.keymap('n', 'q', diff_split_close, { buffer = scratch, desc = 'Close Diff Split' })
  -- Closing a scratch any other way (`:q`, `:bd`) would leave the file window
  -- stuck in diff mode with foldmethod=diff.
  Config.create.autocmd('BufWipeout', {
    buffer = scratch,
    desc = 'Leave diff mode when diff split closes',
    callback = function()
      vim.schedule(function()
        -- Swapping revisions wipes the old scratch *after* the new split is
        -- already up, so only leave diff mode once none is left.
        local wins = vim.api.nvim_tabpage_list_wins(0)
        for _, win in ipairs(wins) do
          if vim.b[vim.api.nvim_win_get_buf(win)].git_diff_split ~= nil then return end
        end
        for _, win in ipairs(wins) do
          vim.api.nvim_win_call(win, function() vim.cmd('diffoff') end)
        end
      end)
    end,
  })
  return scratch
end

local diff_split = function(rev, label)
  return function()
    -- Second press closes; pressing the *other* revision's map swaps to it.
    if diff_split_close() == label then return end

    local root, rel, path = git_file()
    if root == nil then return end
    local filetype = vim.bo[vim.api.nvim_get_current_buf()].filetype

    -- `rev` is a prefix rather than a full object name: ':0:' is the index.
    local lines = read_object(root, rev .. rel, label)
    if lines == nil then return end

    vim.cmd('leftabove vertical new')
    make_scratch(lines, label, filetype, path)
    vim.cmd('diffthis')
    vim.cmd('wincmd p')
    vim.cmd('diffthis')
  end
end

-- Three-way view of a conflicted file: the merge base and "theirs" flanking the
-- working buffer, which keeps its conflict markers and stays editable. Git holds
-- all three in the index for as long as the conflict is unresolved -- stage 1 is
-- the base, 2 is ours, 3 is theirs -- so nothing needs writing to disk. "Ours"
-- gets no pane of its own: it is already in the buffer, above the `=======`.
local three_way = function()
  if diff_split_close() ~= nil then return end

  local root, rel, path = git_file()
  if root == nil then return end
  local conflicted = vim.system(
    { 'git', '-C', root, 'diff', '--name-only', '--diff-filter=U', '--', rel },
    { text = true }
  ):wait()
  if conflicted.code ~= 0 or vim.trim(conflicted.stdout) == '' then
    return vim.notify('No conflict in this file', vim.log.levels.WARN)
  end

  local filetype = vim.bo[vim.api.nvim_get_current_buf()].filetype
  -- An add/add conflict has no common ancestor, so stage 1 may be missing.
  local base = read_object(root, ':1:' .. rel, 'base', true)
  local theirs = read_object(root, ':3:' .. rel, 'theirs')
  if theirs == nil then return end

  local file_win = vim.api.nvim_get_current_win()
  if base ~= nil then
    vim.cmd('leftabove vertical new')
    make_scratch(base, 'base', filetype, path)
    vim.cmd('diffthis')
    vim.api.nvim_set_current_win(file_win)
  end
  vim.cmd('diffthis')

  vim.cmd('rightbelow vertical new')
  make_scratch(theirs, 'theirs', filetype, path)
  vim.cmd('diffthis')
  vim.api.nvim_set_current_win(file_win)
end

-- Locate the conflict block around the cursor. Copes with the default markers
-- and with diff3/zdiff3, which add a `|||||||` base section between the two.
local conflict_at_cursor = function()
  local cursor = vim.fn.line('.')
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

  local first
  for line = cursor, 1, -1 do
    if lines[line]:find('^<<<<<<<') then
      first = line
      break
    end
    -- A closing marker above the cursor means the cursor sits after that block.
    if line < cursor and lines[line]:find('^>>>>>>>') then return nil end
  end
  if first == nil then return nil end

  local base, sep, last
  for line = first + 1, #lines do
    local text = lines[line]
    if text:find('^|||||||') and base == nil then
      base = line
    elseif text:find('^=======') and sep == nil then
      sep = line
    elseif text:find('^>>>>>>>') then
      last = line
      break
    end
  end
  if sep == nil or last == nil or cursor > last then return nil end
  return { first = first, base = base, sep = sep, last = last }
end

local resolve_conflict = function(side)
  return function()
    local conflict = conflict_at_cursor()
    if conflict == nil then return vim.notify('No conflict at cursor', vim.log.levels.WARN) end

    -- With diff3 markers the base sits between `|||||||` and `=======`, so
    -- "ours" ends at whichever of the two comes first.
    local ours = vim.api.nvim_buf_get_lines(0, conflict.first, (conflict.base or conflict.sep) - 1, false)
    local theirs = vim.api.nvim_buf_get_lines(0, conflict.sep, conflict.last - 1, false)
    local kept = ours
    if side == 'theirs' then
      kept = theirs
    elseif side == 'both' then
      kept = vim.list_extend(vim.deepcopy(ours), theirs)
    end

    vim.api.nvim_buf_set_lines(0, conflict.first - 1, conflict.last, false, kept)
    local line = math.min(conflict.first, math.max(vim.api.nvim_buf_line_count(0), 1))
    vim.api.nvim_win_set_cursor(0, { line, 0 })
  end
end

-- Which multi-step operation is mid-flight, so `--continue`/`--abort` reach the
-- right subcommand. These markers live in the Git dir, which is not always
-- `.git` next to the worktree (linked worktrees, submodules).
local merge_operation = function(root)
  local out = vim.system({ 'git', '-C', root, 'rev-parse', '--absolute-git-dir' }, { text = true }):wait()
  if out.code ~= 0 then return nil end
  local git_dir = vim.trim(out.stdout)
  local markers = {
    { 'rebase-merge', 'rebase' }, { 'rebase-apply', 'rebase' }, { 'MERGE_HEAD', 'merge' },
    { 'CHERRY_PICK_HEAD', 'cherry-pick' }, { 'REVERT_HEAD', 'revert' },
  }
  for _, marker in ipairs(markers) do
    if vim.uv.fs_stat(vim.fs.joinpath(git_dir, marker[1])) ~= nil then return marker[2] end
  end
end

local merge_step = function(step)
  return function()
    local root = git_file()
    if root == nil then return end
    local operation = merge_operation(root)
    if operation == nil then
      return vim.notify('No merge, rebase, cherry-pick or revert in progress', vim.log.levels.WARN)
    end
    -- Aborting throws away every resolution made so far, so make it deliberate.
    if step == 'abort' and vim.fn.confirm(('Abort this %s?'):format(operation), '&Yes\n&No', 2) ~= 1 then
      return
    end
    vim.cmd(('vertical Git %s --%s'):format(operation, step))
  end
end

-- Inspect
map('n', '<leader>gg', git_picker('git_diff'), { desc = 'Git Hunks' })
map('n', '<leader>gf', git_picker('git_status'), { desc = 'Git Files' })
map('n', '<leader>gd', function() MiniDiff.toggle_overlay() end, { desc = 'Git Diff Overlay' })
map('n', '<leader>gv', diff_split(':0:', 'index'), { desc = 'Git Diff Split (index)' })
map('n', '<leader>gV', diff_split('HEAD:', 'HEAD'), { desc = 'Git Diff Split (HEAD)' })
map('n', '<leader>gp', '<Cmd>vertical Git diff<CR>', { desc = 'Git Patch' })
map({ 'n', 'x' }, '<leader>gi', function() MiniGit.show_at_cursor() end, { desc = 'Git Info at Cursor' })

-- Stage
map('n', '<leader>gs', do_hunks('apply', 'n'), { desc = 'Git Stage Hunk' })
map('x', '<leader>gs', do_hunks('apply', 'x'), { desc = 'Git Stage Selection' })
map('n', '<leader>gS', do_buffer('apply'), { desc = 'Git Stage Buffer' })
map('n', '<leader>ga', '<Cmd>Git add -- %<CR>', { desc = 'Git Add File' })
map('n', '<leader>gu', unstage_hunks('n'), { desc = 'Git Unstage Hunk' })
map('x', '<leader>gu', unstage_hunks('x'), { desc = 'Git Unstage Selection' })
map('n', '<leader>gU', '<Cmd>Git restore --staged -- %<CR>', { desc = 'Git Unstage File' })

-- Discard
map('n', '<leader>gr', do_hunks('reset', 'n'), { desc = 'Git Reset Hunk' })
map('x', '<leader>gr', do_hunks('reset', 'x'), { desc = 'Git Reset Selection' })
map('n', '<leader>gR', do_buffer('reset'), { desc = 'Git Reset Buffer' })

-- Commit
map('n', '<leader>gc', '<Cmd>vertical Git commit<CR>', { desc = 'Git Commit' })
map('n', '<leader>gC', '<Cmd>vertical Git commit --amend<CR>', { desc = 'Git Commit Amend' })

-- History
map('n', '<leader>gl', git_picker('git_log'), { desc = 'Git Log' })
map('n', '<leader>gL', git_picker('git_log_file'), { desc = 'Git Log File' })
map('n', '<leader>gB', git_picker('git_branches'), { desc = 'Git Branches' })
map('n', '<leader>gt', git_picker('git_stash'), { desc = 'Git Stash' })

-- Conflicts. `]x`/`[x` already step between conflicts (mini.bracketed), and
-- `ga` marks the current file resolved once its markers are gone.
map('n', '<leader>gxo', resolve_conflict('ours'),   { desc = 'Conflict Take Ours' })
map('n', '<leader>gxt', resolve_conflict('theirs'), { desc = 'Conflict Take Theirs' })
map('n', '<leader>gxb', resolve_conflict('both'),   { desc = 'Conflict Take Both' })
map('n', '<leader>gx3', three_way,                  { desc = 'Conflict 3-Way Split' })
map('n', '<leader>gxc', merge_step('continue'),     { desc = 'Conflict Continue' })
map('n', '<leader>gxa', merge_step('abort'),        { desc = 'Conflict Abort' })


--  ( Other ) ==================================================================
map('n', '<leader>ot', function() MiniTrailspace.trim() MiniTrailspace.trim_last_lines() end, { desc = 'Trim file' })
map('n', '<leader>oz', function() MiniMisc.zoom() end, { desc = 'Zoom' })

end)

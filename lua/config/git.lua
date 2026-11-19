-- Git workflow helpers bound under <leader>g in plugin/300_keymap.lua.
--
-- Most exports are factories returning a keymap callback; `three_way` is one itself.
-- Relies on MiniDiff, MiniGit and Snacks being set up by the time one runs.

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

return {
  picker           = git_picker,
  do_hunks         = do_hunks,
  do_buffer        = do_buffer,
  unstage_hunks    = unstage_hunks,
  diff_split       = diff_split,
  three_way        = three_way,
  resolve_conflict = resolve_conflict,
  merge_step       = merge_step,
}

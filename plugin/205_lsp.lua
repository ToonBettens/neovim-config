-- Attach ruff/ty only when the project's own '.venv' actually has the binary
-- installed — that presence is the signal that the project uses the tool at
-- all, and it's also the exact binary to run (no global fallback: a project
-- that doesn't vendor the tool doesn't get the LSP).
-- Not gated by Config.offline: this never touches the network or a compiler
-- (only vim.lsp.start against an already-installed local binary), so there's
-- nothing here for offline/airgapped machines to be protected from.

-- Search upward from `start` for the nearest '.venv/bin/<tool>', skipping
-- any ancestor '.venv' that doesn't actually contain it.
local function find_venv_tool(start, tool)
  local venvs = vim.fs.find('.venv', { path = start, upward = true, type = 'directory', limit = math.huge })
  for _, venv in ipairs(venvs) do
    local bin = vim.fs.joinpath(venv, 'bin', tool)
    if vim.uv.fs_stat(bin) then
      return bin, vim.fs.dirname(venv)
    end
  end
end

-- Attach ruff/ty to `buf` from its project's venv, if present. Also used by
-- the LSP toggle below to re-enable after a manual stop (vim.lsp.start is
-- a no-op if a matching client is already attached, so this is safe to
-- call repeatedly).
local function attach(buf)
  -- Real files only. A scratch buffer ('nofile') carries a filetype for syntax
  -- highlighting but has no path on disk -- the index side of a diff split, a
  -- picker preview, and so on. Its name is not a real path, so the venv search
  -- below would resolve from the wrong place and hand the server a document it
  -- cannot open; ruff answers that by quitting with exit code 2.
  if vim.bo[buf].buftype ~= '' then return end

  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
  for _, tool in ipairs({ 'ruff', 'ty' }) do
    local bin, root = find_venv_tool(dir, tool)
    if bin then
      vim.lsp.start({
        name = tool,
        cmd = { bin, 'server' },
        root_dir = root,
        capabilities = MiniCompletion.get_lsp_capabilities(),
      })
    end
  end
end

Config.load.now_if_args(function()
  Config.create.autocmd('FileType', {
    pattern = 'python',
    desc = "Attach ruff/ty from the project's venv, if present",
    callback = function(ev) attach(ev.buf) end,
  })
end)

--  ( Keymaps ) ===============================================================
Config.load.later(function()
  local map = Config.create.keymap
  local buf = vim.lsp.buf

  -- Capital = action (mutates code); lowercase = lookup (read-only).
  map('n', '<leader>lR', buf.rename,         { desc = 'Rename',             lsp = { method = 'textDocument/rename' } })
  map('n', '<leader>lA', buf.code_action,    { desc = 'Code Action',        lsp = { method = 'textDocument/codeAction' } })
  map('n', '<leader>lF', buf.format,         { desc = 'Format',             lsp = { method = 'textDocument/formatting' } })

  map('n', '<leader>lh', buf.hover,          { desc = 'Hover',              lsp = { method = 'textDocument/hover' } })
  map('n', '<leader>lk', buf.signature_help, { desc = 'Signature Help',     lsp = { method = 'textDocument/signatureHelp' } })
  map('n', '<leader>lg', buf.declaration,    { desc = 'Declaration',        lsp = { method = 'textDocument/declaration' } })

  -- focus = 'list': these are scan-and-jump lists, not query-typing --
  -- start scrolling in normal mode rather than typing in the input.
  map('n', '<leader>ld', function() Snacks.picker.lsp_definitions({ focus = 'list' }) end,      { desc = 'Definitions',      lsp = { method = 'textDocument/definition' } })
  map('n', '<leader>lt', function() Snacks.picker.lsp_type_definitions({ focus = 'list' }) end, { desc = 'Type Definition',  lsp = { method = 'textDocument/typeDefinition' } })
  map('n', '<leader>li', function() Snacks.picker.lsp_implementations({ focus = 'list' }) end,  { desc = 'Implementations',  lsp = { method = 'textDocument/implementation' } })
  map('n', '<leader>lr', function() Snacks.picker.lsp_references({ focus = 'list' }) end,       { desc = 'References',      lsp = { method = 'textDocument/references' } })
  map('n', '<leader>ls', function() Snacks.picker.lsp_symbols({ focus = 'list' }) end,          { desc = 'Document Symbols', lsp = { method = 'textDocument/documentSymbol' } })
  map('n', '<leader>lw', function() Snacks.picker.lsp_workspace_symbols({ focus = 'list' }) end, { desc = 'Workspace Symbols', lsp = { method = 'workspace/symbol' } })

  Snacks.toggle.new({
    name = 'LSP',
    get = function() return #vim.lsp.get_clients({ bufnr = 0 }) > 0 end,
    set = function(state)
      if state then
        attach(vim.api.nvim_get_current_buf())
      else
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
          client:stop()
        end
      end
    end,
  }):map('<leader>yl')
end)

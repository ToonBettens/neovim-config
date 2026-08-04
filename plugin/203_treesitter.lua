Config.load.now_if_args(function()

  -- Treesitter configuration
  local languages = {
    'c', 'vim', 'vimdoc', 'lua', 'query', 'bash', 'tcl',
    'gitignore', 'markdown', 'markdown_inline', 'html',
    'css', 'javascript', 'csv', 'json', 'yaml', 'toml',
    'julia', 'python', 'rust', 'cpp', 'regex', 'systemverilog',
    'vhdl', 'powershell', 'latex'
  }
  local nohighlight = {}
  local noindent = { 'lua', 'vim', 'vimdoc', 'query', 'markdown', 'markdown_inline', 'systemverilog', 'tcl' } -- Currently disabled

  -- Only manage, install and download parsers when not in minimal
  if not Config.minimal then
    vim.pack.add({ "https://github.com/romus204/tree-sitter-manager.nvim" })
    require('tree-sitter-manager').setup({ ensure_installed = languages })
  end

  -- Start treesitters when file is opened
  Config.create.autocmd('FileType', {
    pattern = '*',
    desc = "treesitter",
    callback = function(ev)
      local ft = vim.bo[ev.buf].filetype

      if vim.treesitter.language.add(ft) then
        if not vim.tbl_contains(nohighlight, ft) then
          vim.treesitter.start(ev.buf)
        else
          pcall(vim.treesitter.stop, ev.buf)
        end

        -- NOTE: Disable treesitter indentation!
        -- if not vim.tbl_contains(noindent, ft) then
        --   vim.bo[ev.buf].indentexpr = "v:lua.vim.treesitter.indentexpr()"
        -- else
        --   vim.bo[ev.buf].indentexpr = ""
        -- end

      end
    end
  })
end)

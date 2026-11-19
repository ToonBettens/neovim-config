Config.load.now_if_args(function()

  -- Treesitter configuration
  local languages = {
    'c', 'vim', 'vimdoc', 'lua', 'query', 'bash', 'tcl',
    'gitignore', 'markdown', 'markdown_inline', 'html',
    'css', 'javascript', 'typescript', 'svelte',
    'csv', 'json', 'yaml', 'toml',
    'julia', 'python', 'rust', 'cpp', 'regex', 'systemverilog',
    'vhdl', 'powershell', 'latex'
  }
  local nohighlight = {}
  local noindent = { 'lua', 'vim', 'vimdoc', 'query', 'markdown', 'markdown_inline', 'systemverilog', 'tcl' } -- Currently disabled

  -- Only manage, install and download parsers when not offline
  if not Config.offline then
    -- Parsers must be rebuilt to match the plugin's new queries after an update.
    Config.load.on_packchanged('nvim-treesitter', { 'update' }, function() vim.cmd('TSUpdate') end, ':TSUpdate')
    vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })
    require('nvim-treesitter').install(languages)
  end

  -- Start treesitters when file is opened
  Config.create.autocmd('FileType', {
    pattern = '*',
    desc = "treesitter",
    callback = function(ev)
      local ft = vim.bo[ev.buf].filetype
      -- Parser name, not filetype: 'sh' uses 'bash', 'verilog' uses
      -- 'systemverilog', 'tex' uses 'latex', ...
      local lang = vim.treesitter.language.get_lang(ft)

      if lang and vim.treesitter.language.add(lang) then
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

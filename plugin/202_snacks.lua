local Load = Config.load

Load.now(function()
  require('snacks').setup({
    scroll = { enabled = true },
    bigfile = {
      enabled = true,
      notify = true,
      size = 1.5 * 1024 * 1024,  -- 1.5MB
    },
    notifier = {
      enabled = true,
      style = "minimal",
    },
    picker = {
      ui_select = true,  -- replace 'vim.ui.select' everywhere
    },
    -- image = { enabled = true },
  })
end)

Config.create.autocmd('FileType', {
  pattern = { "snacks_picker_input" },
  desc = 'Disable completion in picker',
  callback = function() vim.b.minicompletion_disable = true end
})

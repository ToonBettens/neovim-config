local Load = Config.load

-- Color agnostic floating windows (completion, explorer, picker, ...)
Config.create.autocmd('ColorScheme', {
  pattern = '*',
  desc = 'Colorscheme agnostic behaviours',
  callback = function()
    vim.api.nvim_set_hl(0, 'FloatTitle',              { bg = 'NONE'                     })
    vim.api.nvim_set_hl(0, 'FloatBorder',             { bg = 'NONE'                     })

    vim.api.nvim_set_hl(0, 'MiniCursorWordCurrent',   { underline = true                })
    vim.api.nvim_set_hl(0, 'MiniCursorWord',          { underline = true                })

    vim.api.nvim_set_hl(0, 'MiniFilesBorder',         { link = 'FloatBorder'            })
    vim.api.nvim_set_hl(0, 'MiniFilesBorderModified', { link = 'DiagnosticFloatingWarn' })
    vim.api.nvim_set_hl(0, 'MiniFilesCursorLine',     { link = 'CursorLine'             })
    vim.api.nvim_set_hl(0, 'MiniFilesFile',           { link = 'MiniFilesFile'          })
    vim.api.nvim_set_hl(0, 'MiniFilesNormal',         { link = 'NormalFloat'            })
    vim.api.nvim_set_hl(0, 'MiniFilesTitle',          { link = 'FloatTitle'             })
    vim.api.nvim_set_hl(0, 'MiniFilesTitleFocused',   { link = 'FloatTitle'             })

    -- mini.diff overlay. By default `MiniDiffOverChangeBuf` links to
    -- `MiniDiffOverChange`, so a removed word and the word replacing it get the
    -- exact same colour and the overlay never says which side is which. Paint
    -- the whole reference line as "old" instead and leave the buffer's own line
    -- alone. Giving `Change` and `Context` one group also drops the per-word
    -- highlighting, since a changed word and the text around it now match.
    vim.api.nvim_set_hl(0, 'MiniDiffOverAdd',         { link = 'DiffAdd'                })
    vim.api.nvim_set_hl(0, 'MiniDiffOverDelete',      { link = 'DiffDelete'             })
    vim.api.nvim_set_hl(0, 'MiniDiffOverChange',      { link = 'DiffDelete'             })
    vim.api.nvim_set_hl(0, 'MiniDiffOverContext',     { link = 'DiffDelete'             })
    vim.api.nvim_set_hl(0, 'MiniDiffOverChangeBuf',   {                                 })
    vim.api.nvim_set_hl(0, 'MiniDiffOverContextBuf',  {                                 })

  end,
})

-- Install colorschemes
Load.now(function()
  vim.pack.add({
    "https://github.com/rebelot/kanagawa.nvim",
    "https://github.com/folke/tokyonight.nvim",
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
    "https://github.com/alexvzyl/nordic.nvim",
  })
end)

-- Enable colorscheme
vim.cmd.colorscheme("rose-pine")

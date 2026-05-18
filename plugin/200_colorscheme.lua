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

    vim.api.nvim_set_hl(0, 'MiniPickBorder',          { link = 'FloatBorder'            })
    vim.api.nvim_set_hl(0, 'MiniPickBorderBusy',      { link = 'DiagnosticFloatingWarn' })
    vim.api.nvim_set_hl(0, 'MiniPickBorderText',      { link = 'FloatFooter'            })
    vim.api.nvim_set_hl(0, 'MiniPickIconDirectory',   { link = 'Directory'              })
    vim.api.nvim_set_hl(0, 'MiniPickIconFile',        { link = 'MiniPickNormal'         })
    vim.api.nvim_set_hl(0, 'MiniPickHeader',          { link = 'DiagnosticFloatingHint' })
    vim.api.nvim_set_hl(0, 'MiniPickMatchCurrent',    { link = 'CursorLine'             })
    vim.api.nvim_set_hl(0, 'MiniPickMatchMarked',     { link = 'Visual'                 })
    vim.api.nvim_set_hl(0, 'MiniPickMatchRanges',     { link = 'DiagnosticFloatingHint' })
    vim.api.nvim_set_hl(0, 'MiniPickNormal',          { link = 'NormalFloat'            })
    vim.api.nvim_set_hl(0, 'MiniPickPreviewLine',     { link = 'CursorLine'             })
    vim.api.nvim_set_hl(0, 'MiniPickPreviewRegion',   { link = 'IncSearch'              })
    vim.api.nvim_set_hl(0, 'MiniPickPrompt',          { link = 'FloatTitle'             })
    vim.api.nvim_set_hl(0, 'MiniPickPromptCaret',     { link = 'MiniPickPrompt'         })
    vim.api.nvim_set_hl(0, 'MiniPickPromptPrefix',    { link = 'MiniPickBorder'         })
  end,
})

-- Install colorschemes
Load.now(function()
  vim.pack.add({
    "https://github.com/rebelot/kanagawa.nvim",
    "https://github.com/folke/tokyonight.nvim",
    "https://github.com/catppuccin/nvim",
    "https://github.com/rose-pine/neovim",
    "https://github.com/alexvzyl/nordic.nvim",
  })
end)

-- Enable colorscheme
vim.cmd.colorscheme("rose-pine")

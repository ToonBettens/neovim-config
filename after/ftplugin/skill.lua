vim.opt_local.commentstring = "; %s"  -- Define commentstring

-- Recognise arguments as space-separated
vim.b.miniai_config = {
  custom_textobjects = {
    a = require('mini.ai').gen_spec.argument({
      brackets = { '%b()' },
      separator = '%s+',
      exclude_regions = { '%b()', '%b[]', '%b{}', '%b""', "%b''" },
    }),
  },
}

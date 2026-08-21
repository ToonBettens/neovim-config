local function set_ft(ft, exts)
  local res = {}
  for _, ext in ipairs(exts) do
    res[ext] = ft
  end
  return res
end

vim.filetype.add({
  extension = vim.tbl_extend('error',
   set_ft('skill', {'il', 'ils', 'ocn'}),
   set_ft('spectre', {'scs'}),
   set_ft('spice', {'sp', 'spi', 'spice', 'cdl'}),
   set_ft('svrf', {'svrf', 'svf', 'drc', 'lvs'}),
   set_ft('text', {'f', 'txt'}),
   set_ft('verilog', {'v'}),
   set_ft('systemverilog', {'sv'})
  ),
  filename = {
    ['.cdsinit'] = 'skill'
  },
  pattern = {
    ['[^/]*/cds%.lib[^/]*$'] = 'cdslib',
  }
})


-- Reconfigure mini.indenscope to work with non-closing indentations
vim.b.miniindentscope_config = {
  options = { border = 'top' }
}

-- `gq` on a docstring paragraph.
--
-- The wrapping itself was never the problem -- it is where `gq` stops. A
-- paragraph text object runs to the next blank line, and the last paragraph of
-- a docstring has none before the closing quotes, so `gqip` reflows `"""` and
-- whatever code follows into the prose. Restrict `gq` to the docstring bodies
-- the range actually covers and hand those back to the built-in formatter,
-- which keeps 'textwidth', 'formatoptions' and indent behaviour as they are.

-- No python parser yet (fresh machine, offline bundle without it): keep the
-- built-in `gq` rather than erroring on every Python file.
local ok_query, docstring_query = pcall(vim.treesitter.query.parse, 'python', [[
  (expression_statement (string (string_content) @doc))
]])
if not ok_query then return end

-- Line ranges (1-based, inclusive) of every docstring body in the buffer. The
-- query matches a bare string expression, so `X = """..."""` -- whose string is
-- wrapped in an `assignment` -- is correctly left out.
local function docstring_bodies()
  local ok, parser = pcall(vim.treesitter.get_parser, 0, 'python')
  if not ok or parser == nil then return {} end
  local trees = parser:parse()
  if trees == nil then return {} end

  local bodies = {}
  for _, tree in ipairs(trees) do
    for _, node in docstring_query:iter_captures(tree:root(), 0) do
      local first, _, last, last_col = node:range()
      -- `string_content` ends where the closing quotes start. When only
      -- indentation precedes them on that row it holds no prose, so drop it --
      -- otherwise `gq` reflows the closing `"""` up into the last sentence.
      if vim.fn.getline(last + 1):sub(1, last_col):match('^%s*$') then last = last - 1 end
      if first <= last then bodies[#bodies + 1] = { first + 1, last + 1 } end
    end
  end
  return bodies
end

-- Reflowing destroys structure, so only even paragraphs are touched: anything
-- with a doctest, a section underline, or a deeper-indented continuation (an
-- `Args:` entry, a nested list, an embedded code block) is left as written.
local function reflowable(first, last)
  local indent = #vim.fn.getline(first):match('^%s*')
  for lnum = first, last do
    local text = vim.fn.getline(lnum)
    if text:match('^%s*>>>') or text:match('^%s*%.%.%.%s') then return false end
    if text:match('^%s*[-=~^`*+#_]+%s*$') then return false end
    if lnum > first and #text:match('^%s*') > indent then return false end
  end
  return true
end

-- Blank-line separated paragraphs within `first`..`last`.
local function paragraphs_in(first, last)
  local found, start = {}, nil
  for lnum = first, last + 1 do
    if lnum > last or vim.fn.getline(lnum):match('^%s*$') then
      if start ~= nil then found[#found + 1] = { start, lnum - 1 } end
      start = nil
    elseif start == nil then
      start = lnum
    end
  end
  return found
end

Config.format_python_docstring = function()
  -- Auto-wrap while typing stays with the built-in behaviour.
  if vim.fn.mode():find('^i') then return 1 end

  local first, last = vim.v.lnum, vim.v.lnum + vim.v.count - 1

  local targets = {}
  for _, body in ipairs(docstring_bodies()) do
    local from, to = math.max(body[1], first), math.min(body[2], last)
    if from <= to then
      vim.list_extend(targets, paragraphs_in(from, to))
    end
  end
  -- A range touching no docstring goes to the built-in, which wraps `#`
  -- comments properly. A range that does touch one is handled entirely here,
  -- so the surrounding code is never reflowed.
  if #targets == 0 then return 1 end

  -- 'formatexpr' has to go while the built-in runs, or `gq` calls back in here.
  local saved = vim.bo.formatexpr
  vim.bo.formatexpr = ''
  -- Bottom-up, so earlier line numbers stay valid as the text above reflows.
  for i = #targets, 1, -1 do
    local from, to = targets[i][1], targets[i][2]
    if reflowable(from, to) then
      pcall(vim.cmd, ('keepjumps normal! %dGgq%dG'):format(from, to))
    end
  end
  vim.bo.formatexpr = saved
  return 0
end

vim.bo.formatexpr = 'v:lua.Config.format_python_docstring()'

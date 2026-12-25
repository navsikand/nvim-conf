-- nvim-cmp source for Lean's backslash Unicode abbreviations.
-- Typing `\alp` shows matching abbreviations (e.g. `α` / `\alpha`);
-- accepting inserts the Unicode symbol and replaces the typed `\alp`.

local source = {}

function source.get_keyword_pattern()
  return [[\\\S*]]
end

function source:is_available()
  return vim.bo.filetype == 'lean'
end

local function symbol_text(symbol)
  -- Some bracket-pair abbreviations use a `$CURSOR` marker.
  return (symbol:gsub('%$CURSOR', ''))
end

function source.complete(_, params, callback)
  local typed = params.context.cursor_before_line:match('\\%S*$')
  if not typed then
    callback({})
    return
  end

  local prefix = typed:sub(2)
  local ok, abbreviations = pcall(function()
    return require('lean.abbreviations').load()
  end)
  if not ok then
    callback({})
    return
  end

  local cmp = require('cmp')
  local items = {}
  for name, symbol in pairs(abbreviations) do
    if vim.startswith(name, prefix) then
      local display = symbol_text(symbol)
      items[#items + 1] = {
        label = display,
        filterText = '\\' .. name,
        word = display,
        kind = cmp.lsp.CompletionItemKind.Constant,
        labelDetails = { detail = '\\' .. name },
        documentation = {
          kind = 'markdown',
          value = ('`\\%s` → `%s`'):format(name, display),
        },
      }
    end
  end

  table.sort(items, function(a, b)
    return a.filterText < b.filterText
  end)
  callback(items)
end

return source

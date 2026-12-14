-- Built-in completion.
-- <C-n>/<C-p> select, <C-y> accept, <C-e> dismiss, <Tab>/<S-Tab> jump in snippets.

-- Completes file names after a `/`, relative to the current file.
local function complete_path(findstart, base)
  local before = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2])
  local dir = before:match '([%w%._~/%-]*/)[%w%._%-]*$'
  if findstart == 1 then
    -- Skip comments (//) and closing tags (</)
    if not dir or dir:find('//', 1, true) or before:find '</[%w]*$' then
      return -2
    end
    return before:find '[%w%._%-]*$' - 1
  end
  if not dir then
    return {}
  end

  local path = vim.fs.normalize(dir)
  if not vim.startswith(path, '/') then
    path = vim.fs.joinpath(vim.fs.dirname(vim.api.nvim_buf_get_name(0)), path)
  end
  local items = {}
  for name, type in vim.fs.dir(path) do
    if vim.startswith(name, base) then
      table.insert(items, { word = name, menu = type == 'directory' and '[dir]' or '[file]' })
    end
  end
  return items
end

vim.o.completefunc = complete_path
vim.o.autocomplete = true
vim.o.autocompletedelay = 100
vim.o.complete = 'o,F,.^5,w^5,b^5' -- LSP, paths, then words from open buffers
vim.o.pumheight = 10
vim.o.completeopt = 'menuone,noselect,fuzzy,popup'
vim.opt.shortmess:append 'cu' -- No "match 1 of 2" or undo/redo messages

-- Some servers ask for this after inserting a function call
vim.lsp.commands['editor.action.triggerParameterHints'] = function()
  vim.lsp.buf.signature_help()
end

-- Adjusts LSP items before they reach the menu.
local function convert(item)
  -- ts_ls gives most items the same sortText, so order those by name
  if item.sortText and not vim.endswith(item.sortText, item.label) then
    item.sortText = item.sortText .. item.label
  end

  -- clangd completes `#include "foo.h"` with the closing quote included. Drop it
  -- when mini.pairs already inserted one.
  local text = vim.tbl_get(item, 'textEdit', 'newText') or ''
  local last = text:match '[">]$'
  local col = vim.api.nvim_win_get_cursor(0)[2]
  if last and vim.api.nvim_get_current_line():sub(col + 1, col + 1) == last then
    return { word = text:sub(1, -2) }
  end
  return {}
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-completion', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method 'textDocument/completion' then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true, convert = convert })
    end
  end,
})

vim.keymap.set('i', '<C-Space>', vim.lsp.completion.get, { desc = 'Trigger LSP completion' })

-- Command line: show matches while typing a `:` command.
vim.o.wildmode = 'noselect:lastused,full'
vim.o.wildoptions = 'pum,fuzzy'
vim.api.nvim_create_autocmd('CmdlineChanged', {
  group = vim.api.nvim_create_augroup('cmdline-completion', { clear = true }),
  pattern = ':',
  callback = function()
    vim.fn.wildtrigger()
  end,
})

-- Keep <Up>/<Down> for command history while the menu is open
for _, key in ipairs { '<Up>', '<Down>' } do
  vim.keymap.set('c', key, function()
    return vim.fn.wildmenumode() == 1 and '<C-e>' .. key or key
  end, { expr = true })
end

-- Mason's bin dir goes on PATH now so servers start for the first file;
-- the mason setup itself (registry, ensure_installed) runs after the first draw.
local mason_bin = vim.fn.stdpath 'data' .. '/mason/bin'
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ':' .. vim.env.PATH
end

-- Inline text for errors only; shared by the config and the <Leader>tv toggle
local severity = vim.diagnostic.severity
local virtual_text = { severity = severity.ERROR, source = 'if_many', spacing = 2 }

-- LSP keymaps
local highlight_group = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(event)
    local map = function(keys, func, desc, mode)
      vim.keymap.set(mode or 'n', keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
    end

    -- Built-in defaults: gra (code_action), grn (rename), grx (codelens),
    -- grr (references), gri (implementation), grt (type_def), gO (symbols),
    -- K (hover), <C-S> (signature_help).
    -- Override some to use fzf-lua instead of quickfix:
    local pick = require 'pick'
    map('grr', pick 'lsp_references', 'Go to references')
    map('gri', pick 'lsp_implementations', 'Go to implementation')
    map('grd', pick 'lsp_definitions', 'Go to definition')
    map('gO', pick 'lsp_document_symbols', 'Document symbols')
    map('gW', pick 'lsp_live_workspace_symbols', 'Workspace symbols')
    map('grt', pick 'lsp_typedefs', 'Go to type definition')
    map('grD', vim.lsp.buf.declaration, 'Go to declaration')
    map('<Leader>d', vim.diagnostic.open_float, 'Show diagnostics')
    map('<Leader>tv', function()
      vim.diagnostic.config { virtual_text = not vim.diagnostic.config().virtual_text and virtual_text }
    end, 'Toggle virtual text')
    map('<Leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }, { bufnr = event.buf })
    end, 'Toggle inlay hints')

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    -- Editing a tag also edits its pair (HTML, JSX)
    if client:supports_method 'textDocument/linkedEditingRange' then
      vim.lsp.linked_editing_range.enable(true, { client_id = client.id })
    end

    -- Document highlight on cursor hold
    if client:supports_method 'textDocument/documentHighlight' then
      vim.api.nvim_clear_autocmds { group = highlight_group, buf = event.buf }
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buf = event.buf,
        group = highlight_group,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buf = event.buf,
        group = highlight_group,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  callback = function(event)
    vim.schedule(function()
      local has_highlight = vim.iter(vim.lsp.get_clients { bufnr = event.buf }):any(function(client)
        return client:supports_method 'textDocument/documentHighlight'
      end)
      if not has_highlight then
        if vim.api.nvim_buf_is_valid(event.buf) then
          vim.api.nvim_buf_call(event.buf, vim.lsp.buf.clear_references)
          vim.api.nvim_clear_autocmds { group = highlight_group, buf = event.buf }
        end
      end
    end)
  end,
})

-- Diagnostics: only errors get inline text, warnings just a gutter sign,
-- info/hints stay hidden until <Leader>d. Nothing updates while typing.
vim.diagnostic.config {
  severity_sort = true,
  update_in_insert = false,
  float = { source = 'if_many' },
  underline = { severity = severity.ERROR },
  signs = { severity = { min = severity.WARN }, text = { [1] = '󰅚 ', [2] = '󰀪 ', [3] = '󰋽 ', [4] = '󰌶 ' } },
  virtual_text = virtual_text,
}

-- nvim-lspconfig provides the base configs; after/lsp/*.lua overrides them.
-- Server name -> mason package that installs it.
local servers = {
  clangd = 'clangd',
  pyright = 'pyright',
  html = 'html-lsp',
  cssls = 'css-lsp',
  lua_ls = 'lua-language-server',
  ts_ls = 'typescript-language-server',
}
vim.lsp.enable(vim.tbl_keys(servers))

-- Install missing servers
require 'later'(function()
  require('mason').setup {}
  local registry = require 'mason-registry'

  local missing = {}
  for server, package in pairs(servers) do
    -- On Termux (Android), clangd and lua_ls are installed system-wide via pkg
    local from_pkg = vim.fn.has 'android' == 1 and (server == 'clangd' or server == 'lua_ls')
    if not from_pkg and not registry.is_installed(package) then
      table.insert(missing, package)
    end
  end

  if #missing > 0 then
    registry.refresh(function()
      for _, package in ipairs(missing) do
        registry.get_package(package):install()
      end
    end)
  end
end)

vim.api.nvim_create_user_command('LspInfo', 'checkhealth vim.lsp', { desc = 'LSP health and status' })

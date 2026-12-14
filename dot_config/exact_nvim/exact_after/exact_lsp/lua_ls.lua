---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      completion = { callSnippet = 'Replace' },
      -- Neovim's own Lua API, including types for vim.uv
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME .. '/lua' } },
    },
  },
}

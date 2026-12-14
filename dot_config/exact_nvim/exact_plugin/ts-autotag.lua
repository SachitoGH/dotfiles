-- Auto-close tags. Renaming pairs is done by the language server (see plugin/lsp.lua).
require 'later'(function()
  require('nvim-ts-autotag').setup { opts = { enable_rename = false } }
end)

vim.loader.enable() -- Cache compiled Lua modules for faster startup

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

-- This config is shared between machines and uses 0.13 APIs. On an older Neovim,
-- say so once instead of failing with a pile of errors.
if vim.fn.has 'nvim-0.13' == 0 then
  vim.notify('This config needs Neovim 0.13+: upgrade with brew or pkg', vim.log.levels.WARN)
  vim.o.loadplugins = false
  return
end

require 'options'
require 'keymaps'
require 'plugins'

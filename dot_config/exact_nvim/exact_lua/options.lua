-- Unused remote-plugin providers: skip their startup checks and health warnings
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'

-- No command line until it's needed; macro recording is shown in the statusline (plugin/mini.lua)
vim.o.cmdheight = 0
vim.o.showmode = false
vim.o.laststatus = 3

if vim.fn.has 'android' == 1 then
  -- Termux: reading the Android clipboard takes ~0.7 s, so `p` must not do it.
  -- Yanks are still copied to Android; <leader>p pastes from it.
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Copy yanks to the Android clipboard',
    group = vim.api.nvim_create_augroup('android-clipboard', { clear = true }),
    callback = function()
      local event = vim.v.event
      if event.operator == 'y' and event.regname == '' then
        vim.fn.setreg('+', event.regcontents, event.regtype)
      end
    end,
  })
  vim.keymap.set({ 'n', 'x' }, '<leader>p', '"+p', { desc = 'Paste from Android' })
else
  vim.schedule(function()
    vim.o.clipboard = 'unnamedplus'
  end)
end

vim.o.breakindent = true
vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 500

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.list = true
vim.o.listchars = { tab = '  ', trail = '·', nbsp = '␣' }

vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 0
vim.o.expandtab = true -- Indent with spaces, so no hidden tab characters get inserted

vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.scrolloffpad = 1 -- Keep the scrolloff margin at the end of the file too
vim.o.confirm = true
vim.o.winborder = 'rounded'
vim.o.pumborder = 'rounded'

-- Folds come from treesitter (plugin/treesitter.lua) and start open.
vim.o.foldlevelstart = 99
vim.o.foldtext = '' -- Show the first line with its normal highlighting

-- Deliberate experimental exception: failure must never block startup.
-- ui2 removes "Press Enter" prompts and highlights the command line.
pcall(function()
  -- With cmdheight = 0, messages go to a small window that closes by itself
  -- instead of covering the statusline.
  require('vim._core.ui2').enable { msg = { targets = 'msg' } }
end)

-- Named explicitly because WSLg sets WAYLAND_DISPLAY, which could make
-- autodetection pick a Wayland tool instead.
if vim.fn.has 'wsl' == 1 then
  vim.g.clipboard = 'win32yank'
end

vim.o.fillchars = { diff = '╱', fold = ' ' }

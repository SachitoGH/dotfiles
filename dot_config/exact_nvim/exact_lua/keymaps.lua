-- [[ Basic Keymaps ]]

-- Built-in <C-l> does this too, but that key is taken by tmux navigation.
-- Cleared cursors can be brought back with gQ.
vim.keymap.set('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace 'nvim.multicursor', 0, -1)
end, { desc = 'Clear search highlight and multicursors' })

-- [[ Basic Autocommands ]]

vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked and pasted text',
  group = vim.api.nvim_create_augroup('highlight-op', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

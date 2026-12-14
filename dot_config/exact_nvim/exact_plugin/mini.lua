local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function()
  local register = vim.fn.reg_recording()
  return (register ~= '' and 'REC @' .. register .. ' ' or '') .. '%2l:%-2v'
end
vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  desc = 'Update the macro indicator',
  callback = vim.schedule_wrap(function()
    vim.cmd.redrawstatus()
  end),
})

local icons = require 'mini.icons'
icons.setup()
icons.mock_nvim_web_devicons()

-- Editing helpers aren't needed for the first screen
require 'later'(function()
  icons.tweak_lsp_kind() -- Icons in the built-in completion menu

  local ai = require 'mini.ai'
  ai.setup {
    n_lines = 500,
    -- mini.ai defaults to an/in/al/il here, which hides Neovim's own textobjects:
    -- an/in grow/shrink the selection, al/il select the whole buffer/current line.
    mappings = {
      around_next = 'aN',
      inside_next = 'iN',
      around_last = 'aL',
      inside_last = 'iL',
    },
    custom_textobjects = {
      f = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }, {}),
      c = ai.gen_spec.treesitter({ a = '@class.outer', i = '@class.inner' }, {}),
      p = ai.gen_spec.treesitter({ a = '@parameter.outer', i = '@parameter.inner' }, {}),
      d = ai.gen_spec.treesitter({ a = '@conditional.outer', i = '@conditional.inner' }, {}),
      o = ai.gen_spec.treesitter({ a = '@loop.outer', i = '@loop.inner' }, {}),
      a = ai.gen_spec.treesitter({ a = '@assignment.outer', i = '@assignment.inner' }, {}),
    },
  }
  -- al/il are native commands, not mappings, so mini.ai's a/i would still swallow them.
  vim.keymap.set({ 'x', 'o' }, 'al', 'al', { desc = 'All lines in buffer' })
  vim.keymap.set({ 'x', 'o' }, 'il', 'il', { desc = 'Inner line' })

  require('mini.surround').setup {
    mappings = {
      add = 'sa',
      delete = 'sd',
      find = 'sf',
      find_left = 'sF',
      highlight = 'sh',
      replace = 'sr',
      update_n_lines = 'sn',
    },
  }

  require('mini.move').setup {
    mappings = {
      left = 'H',
      right = 'L',
      up = 'K',
      down = 'J',
      line_left = '',
      line_right = '',
      line_up = '',
      line_down = '',
    },
  }

  require('mini.pairs').setup {}

  local hipatterns = require 'mini.hipatterns'
  hipatterns.setup {
    highlighters = {
      fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
      hack = { pattern = '%f[%w]()HACK()%f[%W]', group = 'MiniHipatternsHack' },
      todo = { pattern = '%f[%w]()TODO()%f[%W]', group = 'MiniHipatternsTodo' },
      note = { pattern = '%f[%w]()NOTE()%f[%W]', group = 'MiniHipatternsNote' },
    },
  }
end)

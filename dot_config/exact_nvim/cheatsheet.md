# Neovim 0.13 Config Reference

## Plugins

| Plugin | Purpose |
|--------|---------|
| nightfox.nvim | Carbonfox colorscheme |
| conform.nvim | Code formatting (manual, `<leader>f`) |
| fzf-lua | Fuzzy finder (files, grep, LSP, buffers) |
| gitsigns.nvim | Git gutter signs, hunk actions, blame |
| nvim-lspconfig | LSP server config defaults |
| mason.nvim | Auto-install LSP servers |
| mini.nvim | ai, surround, move, pairs, hipatterns, statusline, icons |
| oil.nvim | Floating file explorer (the built-in one is read-only) |
| vim-tmux-navigator | Seamless tmux/vim pane navigation |
| nvim-treesitter | Parser installer (highlight/folds are built-in) |
| nvim-treesitter-textobjects | Textobject move/swap |
| nvim-ts-autotag | Auto-close HTML/JSX tags |

Built-in, no plugin needed: completion, LSP client, plugin manager, undo tree,
multicursor, commenting, snippets, tag pair renaming, file change detection.

LSP servers: clangd, pyright, html, cssls, lua_ls, ts_ls

Formatters (manual): clang-format, Prettier, Stylua

## Keybindings

### Multicursor (built-in)

| Key | Action |
|-----|--------|
| `Q` | Add/remove a cursor here |
| `Q` (visual) | Cursor on each selected line |
| `<C-LeftMouse>` | Add/remove a cursor with the mouse |
| `zq{motion}` | Cursor at every target: `zq*` word under cursor, `zqw` every word |
| `q=` | Toggle follow mode: motions move all cursors |
| `]C/[C` | Next/previous cursor |
| `g<C-a>` | Insert 1, 2, 3… at the cursors |
| `<Esc>` | Clear cursors (and search highlight) |
| `gQ` | Bring the last cursors back |

Rename a word without LSP: `zq*`, `ciw`, type, `<Esc>`.
Cursors on a pattern: `:g/pattern/normal! nQ`. On quickfix items: `:cdo normal! Q`.

### Completion (insert mode, built-in)

| Key | Action |
|-----|--------|
| `<C-n>/<C-p>` | Next/previous item (docs show next to it) |
| `<C-y>` | Accept (expands snippets, adds imports) |
| `<C-e>` | Dismiss |
| `<C-Space>` | Ask the LSP for completions (press twice in tmux, where it's the prefix) |
| `<Tab>/<S-Tab>` | Next/previous snippet field |
| `<C-x><C-f>` | Complete a file path (also automatic after `/`) |
| `<C-s>` | Signature help |

In the command line, matches show while typing a `:` command: `<Tab>` selects,
`<Up>/<Down>` still walk the history.

### Navigation (`<C->`)

| Key | Action |
|-----|--------|
| `<C-h/j/k/l>` | Navigate tmux/vim panes |
| `<C-\>` | Navigate to previous pane |

### Search (`<leader>s`)

| Key | Action |
|-----|--------|
| `sf` | Search files |
| `sg` | Live grep |
| `sw` | Search word under cursor |
| `sh` | Search help tags |
| `sk` | Search keymaps |
| `sd` | Search diagnostics |
| `sr` | Resume last search |
| `ss` | Browse fzf-lua pickers |
| `sn` | Search neovim config |
| `s.` | Search recent files |
| `s/` | Live grep in open files |

| Key | Action |
|-----|--------|
| `<leader>/` | Fuzzy search in buffer |
| `<leader><leader>` | Switch buffer |

### Git Hunks (`<leader>h`)

| Key | Action |
|-----|--------|
| `hs/hr` | Stage/reset hunk (`hs` on a staged hunk unstages it) |
| `hS/hR` | Stage/reset buffer |
| `hp` | Preview hunk |
| `hb` | Blame line |
| `hd/hD` | Diff against index/last commit |
| `[g/]g` | Previous/next hunk |

### Toggle (`<leader>t`)

| Key | Action |
|-----|--------|
| `tb` | Git: Toggle blame line |
| `tD` | Git: Toggle deleted lines |
| `tv` | LSP: Toggle virtual text |
| `th` | LSP: Toggle inlay hints |

### Misc (`<leader>`)

| Key | Action |
|-----|--------|
| `o` | Toggle file explorer |
| `u` | Toggle undo tree |
| `d` | LSP: Show diagnostics |
| `f` | Format buffer, or the selection in visual mode |
| `ap/aP` | Swap with next/prev parameter |

### Phone only (Termux)

| Key | Action |
|-----|--------|
| `y` | Also copies to the Android clipboard |
| `p` | Pastes the last yank/delete from Neovim, not from Android |
| `<leader>p` | Paste from Android (takes about a second) |

### LSP (`gr` prefix)

| Key | Action |
|-----|--------|
| `grr` | Go to references |
| `gri` | Go to implementation |
| `grd` | Go to definition |
| `grD` | Go to declaration |
| `grt` | Go to type definition |
| `grn` | Rename (built-in) |
| `gra` | Code action (built-in) |
| `grx` | Codelens run (built-in) |
| `gO` | Document symbols |
| `gW` | Workspace symbols |
| `K` | Hover (built-in) |
| `gx` | Open link under cursor |

### Code Jump (`<leader>j`)

Lowercase jumps forward; uppercase jumps backward.

| Key | Action |
|-----|--------|
| `jf/jF` | Next/previous function |
| `jc/jC` | Next/previous class |
| `ji/jI` | Next/previous conditional |
| `jl/jL` | Next/previous loop |

### Surround (`s` prefix)

| Key | Action |
|-----|--------|
| `sa` | Add |
| `sd` | Delete |
| `sr` | Replace |
| `sf/sF` | Find right/left |
| `sh` | Highlight |

### Visual Mode

| Key | Action |
|-----|--------|
| `H/J/K/L` | Move selection |
| `an/in` | Grow/shrink selection by syntax node |
| `]n/[n` | Select next/previous syntax node |
| `]N/[N` | Extend selection to the next/previous node |

### Textobjects (after `d`, `c`, `y`, `v`…)

| Key | Action |
|-----|--------|
| `af/if` | Function |
| `ac/ic` | Class |
| `ap/ip` | Parameter |
| `ad/id` | Conditional |
| `ao/io` | Loop |
| `aa/ia` | Assignment |
| `al` / `il` | Whole buffer / current line without indent |
| `aN/iN`, `aL/iL` + object | Same, for the next/last one |

### Folds (treesitter, open by default)

| Key | Action |
|-----|--------|
| `za` | Toggle fold |
| `zM/zR` | Close/open all |

### Misc built-ins

| Key | Action |
|-----|--------|
| `ZR` | Restart Neovim and restore the session |
| `z=` | Spelling suggestions, in the fuzzy picker |
| `gcc`, `gc{motion}` | Toggle comment |
| `]<Space>/[<Space>` | Add an empty line below/above |
| `g<` | Show the last messages again |

### Commands

| Command | Action |
|---------|--------|
| `:Format` | Format buffer/selection (conform) |
| `:packupdate` | Update plugins: review, then `:w` to apply or `:q` to cancel |
| `:packdel ++all` | Delete plugins no longer in the config |
| `:LspInfo` | LSP health check |
| `:lsp restart` | Restart LSP servers |
| `:Mason` | Manage LSP server installations |
| `:restart` | Restart and restore the session (`:restart!` starts clean) |
| `:detach` / `:connect` | Leave Neovim running / reconnect (also `ssh://host`) |
| `:bcd {dir}` | Set the directory for this buffer only |
| `:packadd nvim.difftool` | Then `:DiffTool {a} {b}` compares files or directories |
| `:log` | Open Neovim's log files |

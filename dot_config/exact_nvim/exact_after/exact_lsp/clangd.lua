---@type vim.lsp.Config
return {
  -- Projects without compile_commands.json / compile_flags.txt: clangd can't see
  -- the Makefile's -I flags, so every #include "foo.h" fails. Guess them by adding
  -- each directory under the root that holds headers as a fallback include path.
  -- clangd ignores fallbackFlags whenever real build info exists.
  before_init = function(params)
    if vim.isnil(params.rootUri) then
      return
    end
    local root = vim.uri.to_fname(params.rootUri)
    local skip = { node_modules = true, build = true, target = true, vendor = true }
    local flags, seen = {}, {}
    for path, type in vim.fs.dir(root, {
      depth = 4,
      skip = function(name)
        return not (name:sub(1, 1) == '.' or skip[name])
      end,
    }) do
      if type == 'file' and (path:match '%.h$' or path:match '%.hpp$') then
        local dir = vim.fs.joinpath(root, vim.fs.dirname(path))
        if not seen[dir] then
          seen[dir] = true
          table.insert(flags, '-I' .. vim.fs.normalize(dir))
        end
      end
    end
    params.initializationOptions = vim.tbl_extend('force', params.initializationOptions or {}, { fallbackFlags = flags })
  end,
}

---@type vim.lsp.Config
return {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  -- In order of priority: a workspace, then the module, then the repository.
  -- A module in a subdirectory of the repo gets its own root this way.
  root_markers = { "go.work", "go.mod", ".git" },
  settings = {
    gopls = {
      gofumpt = true,
    },
  },
}

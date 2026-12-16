-- Cargo.toml, pyproject.toml, mise.toml: taplo picks their schemas itself.
-- conform has no TOML formatter, so taplo also formats them on save.
---@type vim.lsp.Config
return {
  cmd = { "taplo", "lsp", "stdio" },
  filetypes = { "toml" },
  root_markers = { ".taplo.toml", "taplo.toml", ".git" },
}

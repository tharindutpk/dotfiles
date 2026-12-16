---@type vim.lsp.Config
return {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  root_markers = { ".git" },
  settings = {
    json = {
      -- package.json, tsconfig.json, biome.json and the rest, matched by file
      -- name against the SchemaStore catalogue.
      schemas = require("schemastore").json.schemas(),
      validate = { enable = true },
    },
  },
}

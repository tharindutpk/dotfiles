---@type vim.lsp.Config
return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = {
    ".luarc.json",
    ".luarc.jsonc",
    ".luacheckrc",
    ".stylua.toml",
    "stylua.toml",
    "selene.toml",
    "selene.yml",
    ".git",
  },
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      completion = {
        callSnippet = "Replace",
      },
      workspace = {
        library = {
          vim.env.VIMRUNTIME,
          -- Plugins installed by vim.pack, so their types and globals resolve.
          vim.fn.stdpath("data") .. "/site/pack/core/opt",
        },
        checkThirdParty = false,
      },
    },
  },
}

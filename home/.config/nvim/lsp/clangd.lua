-- Mason's clangd, the one that matches its clang-format. By bare name the
-- clangd that comes with Xcode's tools could win instead, since Mason's bin
-- directory is appended to PATH (plugins/mason.lua).
local mason_clangd = vim.fn.stdpath("data") .. "/mason/bin/clangd"

---@type vim.lsp.Config
return {
  cmd = { vim.fn.executable(mason_clangd) == 1 and mason_clangd or "clangd" },
  filetypes = { "c", "cpp" },
  -- No Makefile or CMakeLists.txt: CMake projects have one in most
  -- subdirectories, and each would start a clangd of its own. clangd finds
  -- build/compile_commands.json by itself.
  root_markers = {
    "compile_commands.json",
    "compile_flags.txt",
    ".clangd",
    ".git",
  },
}

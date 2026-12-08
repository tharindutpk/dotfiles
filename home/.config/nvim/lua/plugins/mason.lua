local ensure_installed = {
  -- language servers
  "clangd",
  "svelte-language-server",

  -- formatters
  "clang-format",
}

vim.schedule(function()
  require("mason").setup({ PATH = "append" })
  require("fidget").setup()

  require("mason-tool-installer").setup({
    ensure_installed = ensure_installed,
    run_on_start = false,
  })

  require("mason-tool-installer").check_install(false)
end)

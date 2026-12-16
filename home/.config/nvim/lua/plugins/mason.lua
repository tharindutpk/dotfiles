-- Only for tools Homebrew lacks; everything else comes from the Brewfile.
-- None are needed right now, so Mason installs nothing.
local ensure_installed = {}

-- Not scheduled: setup() is what puts Mason's bin directory on PATH, and the
-- file Nvim was started with looks up its language servers before any
-- scheduled code runs, so a server from Mason would miss that first buffer.
-- "append" keeps Homebrew's copy of a tool ahead of Mason's.
require("mason").setup({ PATH = "append" })

vim.schedule(function()
  require("mason-tool-installer").setup({
    ensure_installed = ensure_installed,
    run_on_start = false,
  })

  require("mason-tool-installer").check_install(false)
end)

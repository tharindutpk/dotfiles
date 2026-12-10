---@param event? table autocmd arguments; nil when run by hand
local function try_lint(event)
  if not vim.bo.modifiable or vim.bo.buftype ~= "" then
    return
  end
  -- golangci-lint reads the saved files, not the buffer: on InsertLeave it
  -- would only repeat the last save's findings, at lines that have moved.
  if event and event.event == "InsertLeave" and vim.bo.filetype == "go" then
    return
  end
  require("lint").try_lint()
end

vim.schedule(function()
  -- biome only lints here (prettierd formats), so it needs no biome.json: with
  -- none it applies its recommended rules. Not for JSON, which jsonls checks
  -- against its schema.
  local biome = { "biomejs" }

  require("lint").linters_by_ft = {
    bash = { "shellcheck" },
    go = { "golangcilint" },
    javascript = biome,
    javascriptreact = biome,
    markdown = { "markdownlint" },
    sh = { "shellcheck" },
    typescript = biome,
    typescriptreact = biome,
  }

  vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("tharindutpk_lint", { clear = true }),
    desc = "Run linters for the current file",
    callback = try_lint,
  })

  -- The autocmd misses the file Nvim was started with, read before this ran.
  try_lint()
end)

vim.keymap.set("n", "<leader>l", try_lint, { desc = "Lint current file" })

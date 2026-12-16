-- Started only where tailwindcss is a dependency. Tailwind v4 has no
-- tailwind.config.js to look for, so the nearest package.json is read.
---@param bufnr integer
---@param on_dir fun(root_dir?: string)
local function root_dir(bufnr, on_dir)
  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    return
  end
  local package_json = vim.fs.find("package.json", { path = vim.fs.dirname(file), upward = true })[1]
  if package_json == nil then
    return
  end
  local ok, lines = pcall(vim.fn.readfile, package_json)
  if ok and table.concat(lines, "\n"):find('"tailwindcss"', 1, true) then
    on_dir(vim.fs.dirname(package_json))
  end
end

---@type vim.lsp.Config
return {
  cmd = { "tailwindcss-language-server", "--stdio" },
  filetypes = {
    "css",
    "html",
    "javascript",
    "javascriptreact",
    "scss",
    "typescript",
    "typescriptreact",
  },
  root_dir = root_dir,
  settings = {
    tailwindCSS = {
      -- Class strings passed to these are completed too, as shadcn/ui writes
      -- them: cn("px-4", ...), cva("...", { variants = ... }).
      classFunctions = { "cn", "cva", "clsx" },
    },
  },
}

-- Task runner. <leader>rr lists this project's tasks -- mise.toml, package.json,
-- Cargo.toml, justfile, Makefile and .vscode/tasks.json are read as they are --
-- and runs one in the background. A task that prints file:line errors puts
-- them in the quickfix (walk them with ]q and [q); otherwise you only get a
-- notification, and a macOS one when Nvim is not focused.

-- Tried top to bottom. Nvim's default comes last and covers gcc, clang,
-- go build, go vet and pytest's "file:line: Error" lines.
local errorformat = table.concat({
  [[%\s%#File "%f"\, line %l\, %m]], -- Python traceback
  [[%\s%#File "%f"\, line %l]], -- Python SyntaxError
  [[%\s%#--> %f:%l:%c]], -- rustc, cargo (the message is on the line above)
  [[thread '%m' panicked at %f:%l:%c:]], -- Rust panic; the message is the test
  [[%f(%l\,%c): %m]], -- tsc --pretty false
  [[%f:%l:%c - %m]], -- tsc
  [[%\s%\+%f:%l: %m]], -- go test; run it with -fullpath so the path resolves
}, ",") .. "," .. vim.go.errorformat

-- One line of output in, one quickfix entry out when it points at a file.
-- Line by line on purpose: overseer's own errorformat parser carries
-- half-parsed lines across a restart, so a rerun could bring back the previous
-- run's last error.
local function parse_line(line)
  local item = vim.fn.getqflist({ lines = { line }, efm = errorformat }).items[1]
  if item and item.valid == 1 and item.bufnr > 0 then
    return item
  end
end

vim.schedule(function()
  require("overseer").setup({
    component_aliases = {
      -- Every task gets these, from a template or from <leader>rs.
      default = {
        { "on_output_parse", parser = parse_line },
        -- Only touches the quickfix when the output had errors in it.
        { "on_result_diagnostics_quickfix", open = true },
        "on_exit_set_status",
        { "on_complete_notify", system = "unfocused" },
        -- One entry per command: running it again replaces the old one.
        "unique",
      },
    },
    task_list = {
      keymaps = {
        -- Ctrl-j/k stay window movement (smart-splits); J/K scroll the output.
        ["<C-j>"] = false,
        ["<C-k>"] = false,
        ["J"] = "keymap.scroll_output_down",
        ["K"] = "keymap.scroll_output_up",
      },
    },
  })
end)

---@return overseer.Task|nil
local function last_task()
  local overseer = require("overseer")
  local STATUS = overseer.STATUS
  local task = overseer.list_tasks({
    status = { STATUS.RUNNING, STATUS.SUCCESS, STATUS.FAILURE, STATUS.CANCELED },
    sort = require("overseer.task_list").sort_newest_first,
  })[1]
  if task == nil then
    vim.notify("No task has run yet", vim.log.levels.WARN)
  end
  return task
end

local map = vim.keymap.set

map("n", "<leader>rr", "<cmd>OverseerRun<CR>", { desc = "Run a project task" })
map("n", "<leader>rs", "<cmd>OverseerShell<CR>", { desc = "Run a shell command as a task" })
map("n", "<leader>rt", "<cmd>OverseerToggle<CR>", { desc = "Toggle task list" })

map("n", "<leader>rl", function()
  local task = last_task()
  if task then
    require("overseer").run_action(task, "restart")
  end
end, { desc = "Rerun last task" })

map("n", "<leader>rw", function()
  local task = last_task()
  if task == nil then
    return
  end
  if task:has_component("restart_on_save") then
    task:remove_component("restart_on_save")
    vim.notify("No longer rerunning " .. task.name .. " on save")
  else
    task:set_component({ "restart_on_save", paths = { task.cwd } })
    vim.notify("Rerunning " .. task.name .. " on every save")
  end
end, { desc = "Toggle rerunning last task on save" })

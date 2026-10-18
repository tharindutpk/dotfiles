-- Ctrl-h/j/k/l move between Nvim windows and, past the last one, into the
-- neighbouring tmux pane; tmux.conf binds the same keys the other way round.
-- Not scheduled: loading this is what tells tmux the pane is running Nvim.
local splits = require("smart-splits")
splits.setup({
  mux = {
    backend = "smart-splits-backend-tmux",
    -- Outside tmux this is plain window movement; no need to say so each start.
    warn_if_unusable = false,
  },
  -- Same as tmux.conf: at the outermost window or pane, stay put.
  move = { at_edge = "stop" },
})

local map = vim.keymap.set

map("n", "<C-h>", splits.move_cursor_left, { desc = "Focus left window or pane" })
map("n", "<C-j>", splits.move_cursor_down, { desc = "Focus lower window or pane" })
map("n", "<C-k>", splits.move_cursor_up, { desc = "Focus upper window or pane" })
map("n", "<C-l>", splits.move_cursor_right, { desc = "Focus right window or pane" })

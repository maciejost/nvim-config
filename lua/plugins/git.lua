-- Inline blame for the current line. LazyVim has no toggle for this; use `:Gitsigns toggle_current_line_blame`.
return {
  "lewis6991/gitsigns.nvim",
  opts = {
    current_line_blame = true,
    current_line_blame_opts = { delay = 300 },
    current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> · <summary>",
  },
}

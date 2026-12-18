-- PR review via the `util.octo` extra. The extra enables Projects v2, which needs the
-- `read:project` gh scope (`gh auth refresh -s read:project`); without it, skip the startup error.
return {
  "pwntester/octo.nvim",
  opts = {
    suppress_missing_scope = { projects_v2 = true },
  },
}

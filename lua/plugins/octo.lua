-- PR review via the `util.octo` extra. The extra turns on Projects v2, whose
-- queries need the `read:project` gh scope; without it every PR/issue load
-- fails. Turn it off (or run `gh auth refresh -s read:project` and drop this).
return {
  "pwntester/octo.nvim",
  opts = {
    default_to_projects_v2 = false,
    suppress_missing_scope = { projects_v2 = true },
  },
}

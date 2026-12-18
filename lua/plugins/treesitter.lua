return {
  -- Highlighting for Bazel BUILD/.bzl files in the monorepo.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "starlark" } },
  },
}

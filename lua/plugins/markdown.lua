-- Disable markdownlint for markdown files.
-- The LazyVim `lang.markdown` extra wires markdownlint-cli2 into nvim-lint and
-- conform (as a lint-autofix formatter).
local function strip_markdownlint(list)
  return vim.tbl_filter(function(name)
    return name ~= "markdownlint-cli2"
  end, list or {})
end

return {
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft["markdown"] = {}
      opts.linters_by_ft["markdown.mdx"] = {}
    end,
  },

  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      opts.formatters_by_ft["markdown"] = strip_markdownlint(opts.formatters_by_ft["markdown"])
      opts.formatters_by_ft["markdown.mdx"] = strip_markdownlint(opts.formatters_by_ft["markdown.mdx"])
    end,
  },
}

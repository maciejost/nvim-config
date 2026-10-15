-- Disable markdownlint for markdown files.
-- The LazyVim `lang.markdown` extra wires markdownlint-cli2 into three places:
-- nvim-lint, none-ls diagnostics, and conform (as a lint-autofix formatter).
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
    "nvimtools/none-ls.nvim",
    optional = true,
    opts = function(_, opts)
      opts.sources = vim.tbl_filter(function(source)
        return source.name ~= "markdownlint-cli2"
      end, opts.sources or {})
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

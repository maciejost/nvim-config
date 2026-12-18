-- oxlint + oxfmt, on top of the LazyVim `lang.typescript.oxc` extra.
-- oxlint attaches only when an oxlint config exists (handled by the extra).
-- oxfmt replaces prettier only in projects that have an oxfmt config, so
-- prettier projects keep working unchanged.
local oxfmt_config_files = {
  ".oxfmtrc.json",
  ".oxfmtrc.jsonc",
  "oxfmt.config.ts",
}

local function has_oxfmt_config(ctx)
  return vim.fs.find(oxfmt_config_files, { path = ctx.dirname, upward = true, type = "file", limit = 1 })[1] ~= nil
end

return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      local util = require("conform.util")
      opts.formatters = opts.formatters or {}

      -- The pinned conform release predates its built-in oxfmt formatter.
      opts.formatters.oxfmt = {
        command = util.from_node_modules("oxfmt"),
        args = { "--stdin-filepath", "$FILENAME" },
        stdin = true,
        cwd = util.root_file(oxfmt_config_files),
        condition = function(_, ctx)
          return has_oxfmt_config(ctx)
        end,
      }

      local prettier = opts.formatters.prettier or {}
      local prettier_condition = prettier.condition
      prettier.condition = function(self, ctx)
        if has_oxfmt_config(ctx) then
          return false
        end
        return prettier_condition == nil or prettier_condition(self, ctx)
      end
      opts.formatters.prettier = prettier
    end,
  },
}

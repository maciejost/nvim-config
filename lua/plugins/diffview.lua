-- Review changes side by side, e.g. what Claude just wrote.

local function git(root, args)
  local cmd = vim.list_extend({ "git", "-C", root }, args)
  local res = vim.system(cmd, { text = true }):wait()
  return res.code == 0 and vim.trim(res.stdout) or nil
end

-- Base ref of the current branch: origin's default branch, else origin/main|master, else main|master.
local function base_ref()
  local name = vim.api.nvim_buf_get_name(0)
  local dir = (name ~= "" and vim.uv.fs_stat(vim.fs.dirname(name))) and vim.fs.dirname(name) or vim.uv.cwd()
  local root = git(dir, { "rev-parse", "--show-toplevel" })
  if not root then
    return nil, nil
  end
  local head = git(root, { "symbolic-ref", "--quiet", "--short", "refs/remotes/origin/HEAD" })
  if head and head ~= "" then
    return head, root
  end
  for _, ref in ipairs({ "origin/main", "origin/master", "main", "master" }) do
    if git(root, { "rev-parse", "--verify", "--quiet", ref .. "^{commit}" }) then
      return ref, root
    end
  end
  return nil, root
end

return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  keys = {
    {
      "<leader>gv",
      function()
        if next(require("diffview.lib").views) == nil then
          vim.cmd("DiffviewOpen")
        else
          vim.cmd("DiffviewClose")
        end
      end,
      desc = "Diffview (toggle)",
    },
    { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview file history" },
    {
      "<leader>gm",
      function()
        local base, root = base_ref()
        if not base then
          vim.notify("No base branch found (origin/HEAD, main, master)", vim.log.levels.WARN, { title = "Diffview" })
          return
        end
        vim.cmd("DiffviewOpen " .. base .. "...HEAD -C" .. vim.fn.fnameescape(root))
      end,
      desc = "Diffview vs main",
    },
  },
  opts = {},
}

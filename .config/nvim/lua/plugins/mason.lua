return {
  { "mason-org/mason.nvim", opts = {} },
  {
    "zapling/mason-lock.nvim",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      require("mason-lock").setup({
        lockfile_path = vim.fn.stdpath("config") .. "/mason-lock.json", -- (default)
      })
    end,
  },
}

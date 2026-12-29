vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == "nvim-treesitter" and event.data.kind == "update" then
      vim.cmd.packadd("nvim-treesitter")
      vim.cmd.TSUpdate()
    end
  end,
})

vim.pack.add({
  "https://github.com/kepano/flexoki-neovim",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/folke/snacks.nvim",
  "https://github.com/stevearc/oil.nvim",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/folke/todo-comments.nvim",
  "https://github.com/brenoprata10/nvim-highlight-colors",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
  "https://github.com/nvim-mini/mini.pairs",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/esmuellert/codediff.nvim",
})

require("plugins.ui")
require("plugins.navigation")
require("plugins.syntax")
require("plugins.intelligence")
require("plugins.git")
require("plugins.keymaps")

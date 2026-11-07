return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      delay = 200,
      spec = {
        { "<BS>",      desc = "Decrement Selection", mode = "x" },
        { "<c-space>", desc = "Increment Selection", mode = { "x", "n" } },
      },
    },
    keys = {
      {
        "<leader>?",
        function() require("telescope.builtin").keymaps() end,
        desc = "Search Keymaps",
      },
    },
  }
}

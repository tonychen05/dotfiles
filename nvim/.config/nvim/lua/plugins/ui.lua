vim.o.background = "dark"
require("flexoki").setup({})
vim.cmd.colorscheme("flexoki")

require("mini.icons").setup({})
require("snacks").setup({
  notifier = { enabled = true },
  indent = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  scroll = { enabled = false },
  picker = { enabled = true },
  lazygit = {
    theme = { activeBorderColor = { fg = "WarningMsg", bold = true } },
    config = { os = { editPreset = "" } },
  },
})

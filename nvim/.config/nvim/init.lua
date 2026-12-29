vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("utils")
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.commands")
require("config.workarounds")
require("plugins")

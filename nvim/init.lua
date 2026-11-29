vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

for _, p in ipairs({ "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin", "netrwPlugin", "rplugin", "spellfile_plugin" }) do
  vim.g["loaded_" .. p] = 1
end

vim.env.PATH = table.concat({
  vim.env.PATH,
  vim.fn.expand("~/.dotnet/tools"),
  vim.fn.stdpath("data") .. "/mason/bin",
}, ":")

require("config.options")
require("config.pack")
require("config.lsp")
require("config.format")
require("config.keymaps")
require("config.keymaps_lv")
require("config.autocmds")
require("config.glow")

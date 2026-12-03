require("config.remote_clipboard").setup()
-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
local o = vim.opt
o.guicursor = "n-v-c-i-r-sm:block-blinkon250-blinkoff250"
o.clipboard = ""

o.swapfile = false
o.backup = false
o.writebackup = false

local g = vim.g
g.autoformat = false

-- vim: ts=2 sts=2 sw=2 et

-- Запрос, который dadbod-ui открывает по пункту List у таблицы Informix
vim.g.db_ui_table_helpers = { informix = { List = "SELECT FIRST 200 * FROM {table}" } }

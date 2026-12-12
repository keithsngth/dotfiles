-- Leader must be set before plugins load so their mappings use it.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.lazy")

-- :Learn course and Space ? cheat sheet: local only (gitignored), so only on
-- machines that have them
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/config/course.lua") then
  require("config.course")
end

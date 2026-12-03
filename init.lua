-- Config mínima de Neovim (>= 0.12).
-- Sin gestor de plugins externo: vim.pack viene con Neovim.
-- LSP, autocompletado y comentarios también vienen con Neovim.
--
--   lua/ramiro/options.lua  opciones, autocmds y atajos generales
--   lua/ramiro/plugins.lua  lista de plugins (vim.pack) y su config
--   lua/ramiro/lsp.lua      servidores LSP, autocompletado y diagnósticos

vim.g.mapleader = " "

require("ramiro.options")
require("ramiro.plugins")
require("ramiro.lsp")

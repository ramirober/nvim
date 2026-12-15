-- Opciones, autocmds y atajos generales (sin dependencia de plugins).

-- Indentación: 2 espacios
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.wrap = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true -- colores hex: los usa catppuccin (plugins.lua)

-- OPCIÓN SIN TEMA: usar los colores de la terminal (el tema de Ghostty).
-- Sin termguicolors, Neovim usa los 16 colores ANSI y la terminal los pinta
-- con su paleta. Para activarla:
--   1. Descomenta este bloque.
--   2. Comenta la línea `vim.opt.termguicolors = true` de arriba.
--   3. Comenta `vim.cmd.colorscheme("catppuccin")` en plugins.lua.
--
-- vim.opt.termguicolors = false
--
-- -- El tema default deja varios grupos sin color. Les asigno un color ANSI:
-- -- 1 rojo, 2 verde, 3 amarillo, 4 azul, 5 magenta, 6 cian, 8 gris (+8 = brillante)
-- for group, color in pairs({
-- 	Comment = 8,
-- 	String = 2,
-- 	Constant = 9,
-- 	Function = 4,
-- 	Statement = 5,
-- 	PreProc = 5,
-- 	Type = 3,
-- 	Special = 6,
-- 	Operator = 6,
-- 	Delimiter = 7,
-- 	LineNr = 8,
-- }) do
-- 	vim.api.nvim_set_hl(0, group, { ctermfg = color })
-- end

-- Oculta los "~" después del final del buffer
vim.opt.fillchars = { eob = " " }

-- Borde redondeado en todas las ventanas flotantes (hover, diagnósticos, etc.)
vim.opt.winborder = "rounded"

-- Portapapeles del sistema
vim.opt.clipboard = "unnamed"

-- Auto-recargar archivos modificados fuera de Neovim (agentes IA, git, etc.)
-- autoread ya viene activo por defecto; el checktime es el que dispara la detección.
-- FocusGained es el trigger clave (volver a Neovim tras el agente): instantáneo y sin costo.
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose", "TermLeave" }, {
	callback = function()
		-- No recargar dentro de una terminal: el checktime al volver el foco
		-- recargaría todos los buffers mientras la terminal tiene el foco.
		if vim.bo.buftype == "terminal" then
			return
		end
		if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
			vim.cmd("checktime")
		end
	end,
})

-- Aviso discreto cuando un archivo se recargó solo
vim.api.nvim_create_autocmd("FileChangedShellPost", {
	callback = function()
		vim.notify("Archivo recargado (cambió en disco)", vim.log.levels.INFO)
	end,
})

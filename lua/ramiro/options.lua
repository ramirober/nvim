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
vim.opt.termguicolors = true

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

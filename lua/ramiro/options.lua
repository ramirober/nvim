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

-- Alternar entre los dos últimos archivos
vim.keymap.set("n", "<leader><leader>", "<C-^>")

-- Comentarios (gc/gcc vienen con Neovim)
vim.keymap.set("n", "<leader>n", "gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("x", "<leader>n", "gc", { remap = true, desc = "Toggle comment selection" })
vim.keymap.set("n", "<leader>m", "gcc", { remap = true, desc = "Toggle comment line" })
vim.keymap.set("x", "<leader>m", "gc", { remap = true, desc = "Toggle comment selection" })

-- ¿Hay una ventana del árbol de archivos visible en la pestaña actual?
local function tree_is_open()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" then
			return true
		end
	end
	return false
end

-- Smart buffer close: cierra el buffer, no Neovim. :qa para salir de Neovim.
local function smart_bufclose(opts)
	opts = opts or {}
	local current = vim.api.nvim_get_current_buf()

	if opts.write then
		vim.cmd("w" .. (opts.force and "!" or ""))
	end

	-- Buffers reales: listados, distintos del actual y fuera del árbol
	local real_bufs = vim.tbl_filter(function(b)
		return b.bufnr ~= current and vim.bo[b.bufnr].filetype ~= "NvimTree"
	end, vim.fn.getbufinfo({ buflisted = 1 }))

	if #real_bufs > 0 then
		table.sort(real_bufs, function(a, b)
			return (a.lastused or 0) > (b.lastused or 0)
		end)
		vim.api.nvim_set_current_buf(real_bufs[1].bufnr)
	elseif tree_is_open() then
		-- Último buffer con el árbol abierto: deja un buffer vacío para no
		-- cerrar el árbol al irse la última ventana de edición (simil IDE)
		vim.cmd("enew")
	else
		-- Último buffer sin árbol: no hay nada que preservar, salir
		vim.cmd("qa" .. (opts.force and "!" or ""))
		return
	end
	vim.cmd("bdelete" .. (opts.force and "!" or "") .. " " .. current)
end

vim.api.nvim_create_user_command("Bd", function(c)
	smart_bufclose({ force = c.bang })
end, { bang = true })
vim.api.nvim_create_user_command("Q", function(c)
	smart_bufclose({ force = c.bang })
end, { bang = true })
vim.api.nvim_create_user_command("Wq", function(c)
	smart_bufclose({ write = true, force = c.bang })
end, { bang = true })

vim.keymap.set("n", "<leader>x", smart_bufclose, { desc = "Smart close buffer" })

-- Redirigir comandos nativos a los custom
vim.cmd("cabbrev bd Bd")
vim.cmd("cabbrev q Q")
vim.cmd("cabbrev wq Wq")

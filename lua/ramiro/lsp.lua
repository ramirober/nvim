-- LSP nativo de Neovim. nvim-lspconfig solo aporta la config base de cada
-- servidor (cmd, filetypes, root_markers). Mason instala los binarios.
--
-- Atajos que Neovim ya trae (no hace falta definirlos):
--   K      hover              grn  rename           gra  code action
--   grr    referencias        gri  implementación   gO   símbolos del archivo
--   <C-s>  firma (insert)     ]d/[d  diagnóstico siguiente/anterior

-- Ajustes por servidor --------------------------------------------------------
vim.lsp.config("jdtls", {
	-- Lombok: jdtls necesita lombok.jar como javaagent para entender
	-- @Data y los getters/setters generados (mason ya lo trae con jdtls).
	cmd = {
		"jdtls",
		"--jvm-arg=-javaagent:" .. vim.fn.expand("$HOME/.local/share/nvim/mason/packages/jdtls/lombok.jar"),
	},
})

-- Python: basedpyright hace tipos/hover/goto, ruff hace lint + fixes.
vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				-- El default ("recommended") llena de diagnósticos cualquier código
				-- con numpy/pandas/sklearn.
				typeCheckingMode = "standard",
				diagnosticMode = "openFilesOnly",
				autoImportCompletions = true,
			},
		},
	},
})
vim.lsp.config("ruff", {
	-- El hover de ruff es pobre y pisa al de basedpyright si ambos responden.
	on_attach = function(client)
		client.server_capabilities.hoverProvider = false
	end,
})

vim.lsp.config("lua_ls", {
	settings = { Lua = { diagnostics = { globals = { "vim" } } } },
})

vim.lsp.enable({
	"lua_ls",
	"ts_ls",
	"html",
	"cssls",
	"clangd",
	"jdtls",
	"gopls",
	"hls",
	"bashls",
	"basedpyright",
	"ruff",
})

-- Autocompletado nativo -------------------------------------------------------
-- menuone: muestra el menú con una sola opción. noselect: no elige nada solo.
-- popup: muestra la documentación del item. fuzzy: filtra con coincidencia difusa.
vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
		if client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end
	end,
})

-- Tab: acepta el item elegido, o el primero si no hay ninguno elegido.
-- Enter: acepta solo si hay un item elegido; si no, salto de línea normal.
vim.keymap.set("i", "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return vim.fn.complete_info({ "selected" }).selected == -1 and "<C-n><C-y>" or "<C-y>"
	end
	return "<Tab>"
end, { expr = true, desc = "Aceptar autocompletado" })
vim.keymap.set("i", "<CR>", function()
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
		return "<C-y>"
	end
	return "<CR>"
end, { expr = true, desc = "Aceptar autocompletado o salto de línea" })

-- Diagnósticos ----------------------------------------------------------------
vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 2 },
	float = { focusable = false, prefix = "●" },
	signs = true,
	underline = true,
	update_in_insert = false,
})

-- Atajos propios --------------------------------------------------------------
-- Ordena imports. ts_ls usa un comando propio; el resto, la code action estándar.
local function organize_imports()
	local ts = vim.lsp.get_clients({ bufnr = 0, name = "ts_ls" })[1]
	if ts then
		ts:exec_cmd({
			title = "Organize imports",
			command = "_typescript.organizeImports",
			arguments = { vim.api.nvim_buf_get_name(0) },
		})
	else
		vim.lsp.buf.code_action({
			context = { only = { "source.organizeImports" }, diagnostics = {} },
			apply = true,
		})
	end
end

vim.keymap.set("n", "<leader>h", function()
	vim.lsp.buf.hover({ max_width = 80 })
end, { desc = "Hover" })
vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, { desc = "Rename" })
vim.keymap.set("n", "<leader>g", vim.lsp.buf.definition, { desc = "Ir a la definición" })
vim.keymap.set({ "n", "v" }, "<leader>.", vim.lsp.buf.code_action, { desc = "Code action" })
vim.keymap.set("n", "<leader>w", vim.diagnostic.open_float, { desc = "Ver diagnóstico" })
vim.keymap.set("n", "<leader>,", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Diagnóstico siguiente" })
vim.keymap.set("n", "<leader>o", organize_imports, { desc = "Ordenar imports" })

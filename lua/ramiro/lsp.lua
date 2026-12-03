-- LSP nativo de Neovim. nvim-lspconfig solo aporta la config base de cada
-- servidor (cmd, filetypes, root_markers). Mason instala los binarios.
--
-- Atajos nativos de Neovim (esta config no define otros para LSP):
--   K       hover               grn  rename            gra  code action
--   <C-]>   ir a la definición  grr  referencias       gri  implementación
--   gO      símbolos del archivo                       <C-w>d  ver diagnóstico
--   ]d/[d   diagnóstico siguiente/anterior             <C-s>   firma (insert)
-- Autocompletado: <C-n>/<C-p> para moverte, <C-y> para aceptar, <C-e> para cerrar.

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

-- Diagnósticos ----------------------------------------------------------------
vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 2 },
	float = { focusable = false, prefix = "●" },
	signs = true,
	underline = true,
	update_in_insert = false,
})

-- Ordenar imports: no hay atajo nativo. El filtro de kind es jerárquico, así que
-- "source.organizeImports" también toma "source.organizeImports.ts" de ts_ls.
vim.keymap.set("n", "<leader>o", function()
	vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true })
end, { desc = "Ordenar imports" })

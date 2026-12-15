-- Plugins con vim.pack (incluido en Neovim 0.12).
--   :lua vim.pack.update()   actualiza todos (muestra el diff y pide confirmar)
--   nvim-pack-lock.json      fija las versiones (va al repo)
-- Los plugins se instalan en ~/.local/share/nvim/site/pack/core/opt.

-- Hooks de build: corren al instalar o actualizar un plugin
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "nvim-treesitter" and kind == "update" then
			vim.schedule(function()
				vim.cmd("TSUpdate")
			end)
		end
	end,
})

vim.pack.add({
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/neovim/nvim-lspconfig", -- solo datos: cmd/filetypes de cada servidor
	"https://github.com/mason-org/mason.nvim", -- instala servidores y formatters
	"https://github.com/stevearc/conform.nvim", -- formateo (prettierd, ruff, stylua...)
	"https://github.com/ibhagwan/fzf-lua", -- buscador (usa fzf y rg del sistema)
	"https://github.com/nvim-tree/nvim-tree.lua", -- árbol de archivos
	"https://github.com/nvim-tree/nvim-web-devicons", -- íconos para fzf-lua y nvim-tree
	"https://github.com/lewis6991/gitsigns.nvim", -- signos de git, blame y preview de hunks
})

-- Tema ------------------------------------------------------------------------
require("catppuccin").setup({
	flavour = "mocha",
	transparent_background = true,
	term_colors = true,
	no_italic = true,
	dim_inactive = { enabled = true, shade = "dark", percentage = 0.15 },
	custom_highlights = function(colors)
		return {
			NvimTreeGitNew = { fg = colors.green },
		}
	end,
	integrations = {
		mason = true,
		gitsigns = true,
		nvimtree = true,
		treesitter = true,
		fzf = true,
	},
})
vim.cmd.colorscheme("catppuccin")

-- Treesitter ------------------------------------------------------------------
-- La rama main de nvim-treesitter solo instala parsers y queries.
-- El resaltado lo activa vim.treesitter.start() en cada buffer.
local parsers = {
	"lua",
	"typescript",
	"tsx",
	"javascript",
	"html",
	"css",
	"json",
	"bash",
	"go",
	"java",
	"haskell",
	"c",
	"markdown",
	"markdown_inline",
	"python",
	"toml",
	"yaml",
}
require("nvim-treesitter").install(parsers) -- no hace nada si ya están instalados

vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		-- pcall: si no hay parser para el filetype, queda el resaltado por regex
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

-- Mason -----------------------------------------------------------------------
-- Agrega ~/.local/share/nvim/mason/bin al PATH. :Mason abre la interfaz.
require("mason").setup()

-- Formateo --------------------------------------------------------------------
require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		python = { "ruff_organize_imports", "ruff_format" },
		javascript = { "prettierd" },
		javascriptreact = { "prettierd" },
		typescript = { "prettierd" },
		typescriptreact = { "prettierd" },
		json = { "prettierd" },
		markdown = { "prettierd" },
		html = { "prettierd" },
		css = { "prettierd" },
		scss = { "prettierd" },
		yaml = { "prettierd" },
		go = { "gofmt" },
		c = { "clang_format" },
		cpp = { "clang_format" },
		sql = { "sql_formatter" },
	},
})
vim.keymap.set({ "n", "v" }, "<leader>f", function()
	require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format file" })

-- Buscador --------------------------------------------------------------------
local fzf = require("fzf-lua")
fzf.setup({
	winopts = { preview = { hidden = true } },
	fzf_opts = { ["--no-hscroll"] = true },
	files = { formatter = "path.filename_first" },
	grep = {
		formatter = "path.filename_first",
		-- Búsqueda literal como VSCode: sin regex, los espacios y ( ) . * son texto.
		-- Los globs siguen funcionando: `texto -- src/**`
		rg_opts = "--column --line-number --no-heading --color=always --smart-case "
			.. "--max-columns=4096 --fixed-strings -e",
	},
	buffers = { formatter = "path.filename_first" },
})
fzf.register_ui_select() -- vim.ui.select (code actions, etc.) usa fzf

vim.keymap.set("n", "<leader>p", fzf.files, { desc = "Buscar archivos" })
vim.keymap.set("n", "<leader>l", fzf.live_grep, { desc = "Buscar texto (rg)" })
vim.keymap.set("n", "<leader>b", fzf.buffers, { desc = "Buffers abiertos" })
vim.keymap.set("n", "<leader>s", fzf.git_status, { desc = "Archivos con cambios en git" })
vim.keymap.set("n", "<leader>/", fzf.resume, { desc = "Retomar la última búsqueda" })

-- Árbol de archivos -----------------------------------------------------------
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
require("nvim-tree").setup({
	view = { width = 35 },
	update_focused_file = { enable = true }, -- marca el archivo actual en el árbol
	renderer = {
		group_empty = true,
		highlight_git = "name", -- colorea el nombre según git (ignorados en gris)
		icons = { show = { git = false } }, -- sin íconos de git (◌ ★ ✗), solo colores
	},
	filters = {
		dotfiles = false, -- muestra los archivos ocultos (.env, .config...)
		git_ignored = false, -- muestra los archivos de .gitignore
		custom = { "^.git$", ".DS_Store" },
	},
})
vim.keymap.set("n", "<leader>e", require("nvim-tree.api").tree.toggle, { desc = "Mostrar/ocultar árbol" })

-- Git -------------------------------------------------------------------------
local gitsigns = require("gitsigns")
gitsigns.setup({
	signs = {
		add = { text = "┃" },
		change = { text = "┃" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "┆" },
	},
	current_line_blame = true,
	current_line_blame_opts = { delay = 500 },
	current_line_blame_formatter = " <author> • <author_time:%R> • <summary>",
})
vim.keymap.set("n", "<leader>d", gitsigns.preview_hunk_inline, { desc = "Ver hunk" })
vim.keymap.set("n", "]h", function()
	gitsigns.nav_hunk("next")
end, { desc = "Hunk siguiente" })
vim.keymap.set("n", "[h", function()
	gitsigns.nav_hunk("prev")
end, { desc = "Hunk anterior" })

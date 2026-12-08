vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/hrsh7th/cmp-nvim-lsp",
	"https://github.com/stevearc/conform.nvim",
}, { confirm = false })

local servers = {
	clangd = {
		cmd = {
			"clangd",
			"--clang-tidy",
		},
	},

	rust_analyzer = {
		settings = {
			["rust-analyzer"] = {
				check = { command = "clippy" },
				cargo = { allFeatures = true },
			},
		},
	},

	pylsp = {
		plugins = {
			pycodestyle = { enabled = false },
			mccabe = { enabled = false },
			pyflakes = { enabled = false },
			autopep8 = { enabled = false },
			yapf = { enabled = false },
			black = { enabled = false },
			pylsp_black = { enabled = false },
		},
	},

	ruff = {},

	bashls = { filetypes = { "sh", "bash" } },

	lua_ls = {
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				workspace = {
					checkThirdParty = false,
					library = { vim.env.VIMRUNTIME },
				},
				diagnostics = { globals = { "vim" } },
				telemetry = { enable = false },
			},
		},
	},
}

local capabilities = require("cmp_nvim_lsp").default_capabilities()
for name, config in pairs(servers) do
	vim.lsp.config(name, { capabilities = capabilities })
	vim.lsp.config(name, config)
	vim.lsp.enable(name)
end

require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		sh = { "shfmt" },
		bash = { "shfmt" },
		python = { "ruff_format" },
	},
	format_on_save = {
		timeout_ms = 1000,
		lsp_format = "fallback",
	},
})

vim.keymap.set("n", "<leader>xx", vim.diagnostic.setloclist)

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(args)
		local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
		local buf = args.buf

		local function map(lhs, rhs, mode)
			vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf })
		end

		map("gd", vim.lsp.buf.definition)
		map("gD", vim.lsp.buf.declaration)
		map("<leader>rn", vim.lsp.buf.rename)
		map("<leader>ca", vim.lsp.buf.code_action, { "n", "v" })
		map("<leader>ds", vim.lsp.buf.document_symbol)

		if client:supports_method("textDocument/implementation") then
			map("gi", vim.lsp.buf.implementation)
		end

		if client.name == "clangd" then
			map("<leader>h", "<cmd>LspClangdSwitchSourceHeader<cr>")
		end

		if client:supports_method("textDocument/inlayHint") then
			map("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
			end)
		end
	end,
})

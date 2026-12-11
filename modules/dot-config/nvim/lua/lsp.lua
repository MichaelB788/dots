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
	rust_analyzer = {},
	pylsp = {},
	ruff = {},
	bashls = {},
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
		local bufnr = args.buf

		local function map(mode, l, r, opts)
			opts = opts or {}
			opts.buffer = bufnr
			vim.keymap.set(mode, l, r, opts)
		end

		map("n", "gd", vim.lsp.buf.definition)
		map("n", "gD", vim.lsp.buf.declaration)
		map("n", "<leader>rn", vim.lsp.buf.rename)
		map("n", "<leader>ca", vim.lsp.buf.code_action)
		map("n", "<leader>ds", vim.lsp.buf.document_symbol)

		if client:supports_method("textDocument/implementation") then
			map("n", "gi", vim.lsp.buf.implementation)
		end

		if client.name == "clangd" then
			map("n", "<leader>hh", "<cmd>LspClangdSwitchSourceHeader<cr>")
		end
	end,
})

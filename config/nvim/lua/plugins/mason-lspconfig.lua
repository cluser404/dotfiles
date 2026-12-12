return {
	"mason-org/mason-lspconfig.nvim",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} },
		"neovim/nvim-lspconfig",
	},
	config = function()
		vim.lsp.config("basedpyright", {
			settings = {
				basedpyright = {
					analysis = {
						typeCheckingMode = "standard",
					},
				},
			},
		})

		-- ruff does the linting and formatting; basedpyright does hover
		vim.lsp.config("ruff", {
			on_attach = function(client, _)
				client.server_capabilities.hoverProvider = false
			end,
		})

		-- installs these and enables each one (vtsls and vue_ls are configured
		-- in config/vuesetup.lua)
		require("mason-lspconfig").setup({
			ensure_installed = {
				"basedpyright",
				"ruff",
				"clangd",
				"cssls",
				"djlsp",
				"eslint",
				"html",
				"marksman",
				"svelte",
				"tailwindcss",
				"vtsls",
				"vue_ls",
			},
			automatic_enable = true,
		})

		-- mason packages that are not language servers: the formatter conform.lua
		-- runs, and the CLI nvim-treesitter needs to build parsers
		local registry = require("mason-registry")
		registry.refresh(function()
			for _, name in ipairs({ "prettier", "tree-sitter-cli" }) do
				local ok, pkg = pcall(registry.get_package, name)
				if ok and not pkg:is_installed() and not pkg:is_installing() then
					pkg:install()
				end
			end
		end)
	end,
}

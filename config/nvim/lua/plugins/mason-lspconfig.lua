return {
	"mason-org/mason-lspconfig.nvim",
	dependencies = {
		{ "mason-org/mason.nvim", opts = {} },
		"neovim/nvim-lspconfig",
	},
	config = function()
		require("mason").setup {
			ensure_installed = {}
		}

		vim.lsp.config("basedpyright", {
			settings = {
				basedpyright = {
					analysis = {
						typeCheckingMode = "standard",
					},
				},
			},
		})

		vim.lsp.config("ruff", {
			on_attach = function(client, _)
				client.server_capabilities.hoverProvider = false
			end,
		})

		require("mason-lspconfig").setup {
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
			},
			automatic_installation = true,
			automatic_enable = true,
		}
	end,
}

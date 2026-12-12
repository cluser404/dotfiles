-- Neovim 0.11+ leaves inline diagnostics off and maps few LSP keys itself
-- (grr, gra, grn, gri, K ...); this adds what is missing.
vim.diagnostic.config({
	virtual_text = { spacing = 2, source = "if_many" },
	severity_sort = true,
	float = { border = "rounded", source = true },
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
		end
		map("gd", vim.lsp.buf.definition, "Go to definition")
		map("gD", vim.lsp.buf.declaration, "Go to declaration")
	end,
})

-- The "main" branch of nvim-treesitter: it only installs parsers (it needs the
-- tree-sitter CLI, which plugins/mason-lspconfig.lua installs, and a C
-- compiler). Highlighting is started below with Neovim's own treesitter.
return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.setup({})

		-- parsers every session should have; any other language gets its parser
		-- the first time a file of that type is opened
		local wanted = {
			"bash", "c", "cpp", "css", "html", "javascript", "json", "lua",
			"markdown", "markdown_inline", "python", "query", "tsx",
			"typescript", "vim", "vimdoc", "vue", "yaml",
		}
		local have = ts.get_installed()
		local missing = vim.tbl_filter(function(lang)
			return not vim.list_contains(have, lang)
		end, wanted)
		if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
			ts.install(missing)
		end

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				local lang = vim.treesitter.language.get_lang(args.match)
				if not lang then
					return
				end
				local function start()
					if vim.api.nvim_buf_is_valid(args.buf) then
						pcall(vim.treesitter.start, args.buf, lang)
					end
				end
				if vim.list_contains(ts.get_installed(), lang) then
					start()
				elseif vim.list_contains(ts.get_available(), lang)
					and vim.fn.executable("tree-sitter") == 1 then
					ts.install(lang):await(function()
						vim.schedule(start)
					end)
				end
			end,
		})
	end,
}

-- 1. Customize the clangd configuration using the new native API
vim.lsp.config('clangd', {
	cmd = {
		"clangd",
		"--background-index",
		-- This flag allows clangd to use your custom ESP-IDF compilers:
		-- clangd expands the glob itself; vim.fn.expand() would glob it here too
		-- and return every match (131 files), which is slow and breaks the flag
		"--query-driver=" .. vim.uv.os_homedir() .. "/.espressif/tools/**/*gcc*"
	}
})

-- 2. Turn clangd on so it actively monitors C/C++ files
vim.lsp.enable('clangd')

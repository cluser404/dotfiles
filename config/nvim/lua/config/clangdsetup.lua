-- 1. Customize the clangd configuration using the new native API
vim.lsp.config('clangd', {
  cmd = {
    "clangd",
    "--background-index",
    -- This flag allows clangd to use your custom ESP-IDF compilers:
    "--query-driver=" .. vim.fn.expand("~/.espressif/tools/**/*gcc*")
  }
})

-- 2. Turn clangd on so it actively monitors C/C++ files
vim.lsp.enable('clangd')

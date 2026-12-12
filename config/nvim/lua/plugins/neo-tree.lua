return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- Requires a Nerd Font for file icons
    "MunifTanjim/nui.nvim",
  },
  lazy = false,
  keys = {
    { "<leader>fe", "<cmd>Neotree toggle<cr>", desc = "Toggle Neo-tree" },
    { "<leader>fo", "<cmd>Neotree focus<cr>", desc = "Focus Neo-tree" },
  },
  opts = {
    close_if_last_window = true,
    window = {
      position = "left",
      width = 28,
      mappings = {
        ["<space>"] = "none",
      },
    },
    filesystem = {
      follow_current_file = {
        enabled = true,
      },
      use_libuv_file_watcher = true,
      filtered_items = {
        hide_dotfiles = false,
      },
    },
    default_component_configs = {
      indent = {
        with_expanders = true,
      },
    },
  },
}


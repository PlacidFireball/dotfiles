return {
  "petertriho/nvim-scrollbar",
  dependencies = {
    "lewis6991/gitsigns.nvim"
  },
  config = function()
    vim.g.scrollbar_v2_notice = false
    require("scrollbar").setup {}
  end
}

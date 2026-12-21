-- Languages without a LazyVim extra (the extras themselves are in lazyvim.json,
-- toggle them with :LazyExtras).
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- QML (quickshell): Qt 6's own server, not available in Mason.
        -- ~/.config/quickshell/.qmlls.ini lets it resolve the Quickshell imports.
        qmlls = {
          cmd = { "qmlls6" },
          mason = false,
        },
        -- shell scripts (uses shellcheck for diagnostics when installed)
        bashls = {},
      },
    },
  },

  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "shellcheck", "shfmt" } },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "bash", "c", "cpp", "cmake", "dockerfile", "json", "latex", "make",
        "markdown", "markdown_inline", "python", "qmljs", "regex", "toml",
        "typst", "yaml",
      },
    },
  },

  -- LaTeX: compiled PDFs open in zathura (forward/inverse search work with it)
  {
    "lervag/vimtex",
    init = function()
      vim.g.vimtex_view_method = "zathura"
    end,
  },
}

-- Diagnostic look: "■" before inline messages, plain symbols in the gutter
local sev = vim.diagnostic.severity

return {
  "neovim/nvim-lspconfig",
  opts = {
    diagnostics = {
      virtual_text = { prefix = "■" },
      signs = {
        text = {
          [sev.ERROR] = "✗",
          [sev.WARN] = "!",
          [sev.INFO] = "i",
          [sev.HINT] = "»",
        },
      },
    },
  },
}

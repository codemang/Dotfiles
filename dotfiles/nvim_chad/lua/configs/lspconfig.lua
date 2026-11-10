-- Uses the Neovim 0.11+ API (vim.lsp.config / vim.lsp.enable). nvim-lspconfig is still
-- installed, but only to supply each server's default cmd/filetypes/root markers.
local nvlsp = require "nvchad.configs.lspconfig"

-- NvChad's highlight groups and diagnostic styling. (Not nvlsp.defaults(): the pinned
-- NvChad version still calls the deprecated require("lspconfig") inside it.)
dofile(vim.g.base46_cache .. "lsp")
require("nvchad.lsp").diagnostic_config()

-- Settings shared by every server.
vim.lsp.config("*", {
  on_init = nvlsp.on_init,
  capabilities = nvlsp.capabilities,
})

-- Buffer-local LSP mappings, for whichever server attaches.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    require "mappings.lsp"(args.buf)
  end,
})

-- Place server overrides here.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = {
        library = {
          vim.fn.expand "$VIMRUNTIME/lua",
          vim.fn.expand "$VIMRUNTIME/lua/vim/lsp",
          vim.fn.stdpath "data" .. "/lazy/ui/nvchad_types",
          vim.fn.stdpath "data" .. "/lazy/lazy.nvim/lua/lazy",
          "${3rd}/luv/library",
        },
        maxPreload = 100000,
        preloadFileSize = 10000,
      },
    },
  },
})

vim.lsp.enable { "lua_ls", "pyright", "ruby_lsp", "clangd" }

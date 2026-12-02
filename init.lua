-- init.lua
vim.loader.enable()
vim.opt.packpath:prepend(vim.fn.stdpath("data") .. "/site")

vim.g.mapleader = ' '

require("config")

vim.schedule(function()
    vim.pack.add({
        {
            src = "https://github.com/nvim-treesitter/nvim-treesitter",
            branch = "main"
        },
        { src = "https://github.com/Saghen/blink.lib" },
        {
            src = "https://github.com/Saghen/blink.cmp",
            branch = "main",
        },
        { src = "https://github.com/nvim-tree/nvim-web-devicons" },
        { src = "https://github.com/rafamadriz/friendly-snippets" },
        { src = "https://github.com/ibhagwan/fzf-lua" },
        { src = "https://forge.barrettruth.com/barrettruth/canola.nvim" },
        { src = "https://github.com/sindrets/diffview.nvim" },
        { src = "https://github.com/lewis6991/gitsigns.nvim" },
        { src = "https://github.com/NeogitOrg/neogit" },
        { src = "https://github.com/echasnovski/mini.pairs" },
        { src = "https://github.com/b0o/schemastore.nvim" },
        { src = "https://github.com/brenoprata10/nvim-highlight-colors" },
        { src = "https://github.com/kylechui/nvim-surround" },
        { src = "https://github.com/folke/snacks.nvim" },
        { src = "https://github.com/coder/claudecode.nvim" },
        { src = "https://github.com/nvim-lua/plenary.nvim" },
        { src = "https://github.com/CopilotC-Nvim/CopilotChat.nvim" },
        { src = "https://github.com/natori-hrj/databricks.nvim" },
        { src = "https://github.com/meanderingprogrammer/render-markdown.nvim" },
        { src = "https://github.com/kevalin/mermaid.nvim" },
        {
            src = "https://github.com/obsidian-nvim/obsidian.nvim",
            version = vim.version.range "*",
        },
    })

    require("config.lsp")
    require("plugins")
    require("custom")
end)

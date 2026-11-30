return {
    {
        "mikavilpas/yazi.nvim",
        version = "*",
        event = "VeryLazy",
        dependencies = {
            { "nvim-lua/plenary.nvim", lazy = true },
        },
        keys = {
            {
                "<leader>e",
                "<cmd>Yazi<cr>",
                mode = { "n", "v" },
                desc = "Open yazi at the current file",
            },
            {
                "<leader>o",
                "<cmd>Yazi cwd<cr>",
                desc = "Open yazi in the working directory",
            },
            {
                "<c-up>",
                "<cmd>Yazi toggle<cr>",
                desc = "Resume the last yazi session",
            },
        },
        opts = {
            -- `nvim .` / `:e somedir` open yazi instead of netrw
            open_for_directories = true,
            keymaps = {
                show_help = "<f1>",
            },
        },
        init = function()
            -- netrw would grab directories before yazi.nvim can
            vim.g.loaded_netrwPlugin = 1
        end,
    },
}

return {
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({
                check_ts = true, -- use treesitter to avoid pairing inside strings/comments
            })

            -- Add "()" after confirming a function/method in nvim-cmp
            local ok, cmp = pcall(require, "cmp")
            if ok then
                cmp.event:on(
                    "confirm_done",
                    require("nvim-autopairs.completion.cmp").on_confirm_done()
                )
            end
        end,
    },
}

return {
    -- Fallback when no skwd palette has been generated yet
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = true,
        opts = {
            flavour = "mocha",
            term_colors = true,
            transparent_background = true,
            float = { transparent = true },
        },
    },
    {
        "nvim-mini/mini.base16",
        version = false,
        priority = 1000,
        lazy = false,
        config = function()
            vim.cmd.colorscheme("skwd")

            -- Reload when skwd-wall-v2 writes a new scheme (wallpaper change).
            -- Watch the directory, since the file may be replaced rather than
            -- written in place.
            local dir = vim.fn.expand("~/.cache/skwd-wall-v2")
            local watcher = vim.uv.new_fs_event()
            local timer = vim.uv.new_timer()
            if not (watcher and timer) or vim.fn.isdirectory(dir) == 0 then
                return
            end

            watcher:start(dir, {}, function(err, filename)
                if err or filename ~= "scheme.json" then
                    return
                end
                -- Debounce: the file can change several times in a row
                timer:stop()
                timer:start(200, 0, vim.schedule_wrap(function()
                    if vim.g.colors_name == "skwd" then
                        vim.cmd.colorscheme("skwd")
                    end
                end))
            end)
        end,
    },
}

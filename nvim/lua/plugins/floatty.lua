-- Floating shell, created on first use. The F5 runner in init.lua has its own
-- floatty instance. A count picks another shell: 2<leader>t
local shell

local function toggle_shell()
    shell = shell or require("floatty").setup({
        cmd = "fish",
        window = { title = " Shell " },
    })
    shell.toggle()
end

return {
    {
        "ingur/floatty.nvim",
        lazy = true,
        keys = {
            { "<leader>t", toggle_shell, desc = "Toggle floating shell" },
            -- Not <leader>t: mapping it in terminal mode would delay every
            -- space typed in the shell
            { "<A-t>", toggle_shell, mode = "t", desc = "Toggle floating shell" },
        },
    },
}

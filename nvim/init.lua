-- Leader keys (set before loading plugins)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Basic editor settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.termguicolors = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.scrolloff = 8
-- Compile and run the current file with F5, in a floating terminal
local run_term, run_cmd, run_buf
vim.keymap.set("n", "<F5>", function()
    vim.cmd("write")

    local file = vim.fn.expand("%:p")
    local ext = vim.fn.expand("%:e")
    local output = vim.fn.expand("%:p:r")

    local commands = {
        c = "gcc " .. vim.fn.shellescape(file)
            .. " -o " .. vim.fn.shellescape(output)
            .. " && " .. vim.fn.shellescape(output),

        cpp = "g++ " .. vim.fn.shellescape(file)
            .. " -o " .. vim.fn.shellescape(output)
            .. " && " .. vim.fn.shellescape(output),

        py = "python3 " .. vim.fn.shellescape(file),
    }

    -- Rust: use cargo inside a Cargo project, otherwise plain rustc
    local cargo_toml = vim.fs.find("Cargo.toml", {
        upward = true,
        path = vim.fn.expand("%:p:h"),
    })[1]
    if cargo_toml then
        commands.rs = "cd " .. vim.fn.shellescape(vim.fs.dirname(cargo_toml))
            .. " && cargo run"
    else
        commands.rs = "rustc " .. vim.fn.shellescape(file)
            .. " -o " .. vim.fn.shellescape(output)
            .. " && " .. vim.fn.shellescape(output)
    end

    local command = commands[ext]

    if not command then
        vim.notify("No run command configured for ." .. ext,
            vim.log.levels.WARN)
        return
    end

    -- floatty reuses a live terminal buffer instead of rerunning its command,
    -- so drop the previous run to get a fresh one
    run_cmd = { "fish", "-lc", command }
    if run_buf and vim.api.nvim_buf_is_valid(run_buf) then
        vim.api.nvim_buf_delete(run_buf, { force = true })
    end

    run_term = run_term or require("floatty").setup({
        cmd = function()
            return run_cmd
        end,
        on_open = function(_, buf)
            run_buf = buf
        end,
        window = { title = " Run " },
    })
    run_term.toggle({ id = 1 })
end, { desc = "Compile and run current file" })

vim.keymap.set("n", "<leader>r", function()
    vim.api.nvim_feedkeys(
        vim.api.nvim_replace_termcodes("<F5>", true, false, true),
        "m",
        false
    )
end, { desc = "Run current file" })

-- Leave terminal mode with a double Esc (single Esc still reaches the shell)
vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Move between windows straight from terminal mode
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "Window left" })
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "Window down" })
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "Window up" })
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "Window right" })

-- Load lazy.nvim
require("config.lazy")

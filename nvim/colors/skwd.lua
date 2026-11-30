-- Colorscheme generated from the current skwd wallpaper palette.
-- skwd-wall-v2 writes a base16 + Material scheme to this file on every
-- wallpaper change; fall back to catppuccin if it's missing or invalid.
local path = vim.fn.expand("~/.cache/skwd-wall-v2/scheme.json")

local ok, scheme = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
end)

if not ok or type(scheme) ~= "table" or type(scheme.base16) ~= "table" then
    vim.cmd.colorscheme("catppuccin")
    return
end

local palette = vim.deepcopy(scheme.base16)

-- Match the terminal background (ghostty uses the Material "surface" colour)
local surface = vim.tbl_get(scheme, "colors", "surface", "default", "color")
if surface then
    palette.base00 = surface
end

-- matugen's base07 is a dark surface tone, but base16 expects the
-- brightest foreground there
palette.base07 = palette.base06

vim.cmd("highlight clear")
require("mini.base16").setup({ palette = palette, use_cterm = false })

-- Let the terminal's translucent background show through, popups included
for _, group in ipairs({
    "NormalFloat", "FloatBorder", "FloatTitle", "FloatFooter", "Pmenu",
    "PmenuSbar", "PmenuExtra", "PmenuKind", "WhichKeyFloat", "LazyNormal",
    "MasonNormal", "TelescopeNormal", "TelescopeBorder", "TelescopePromptNormal",
    "TelescopePromptBorder", "TelescopeResultsNormal", "TelescopeResultsBorder",
    "TelescopePreviewNormal", "TelescopePreviewBorder", "TelescopeTitle",
    "TelescopePromptTitle", "TelescopeResultsTitle", "TelescopePreviewTitle",
    "Normal", "NormalNC", "SignColumn", "LineNr", "LineNrAbove", "LineNrBelow",
    "CursorLineNr", "CursorLineSign", "FoldColumn", "EndOfBuffer", "StatusLine",
    "StatusLineNC", "TabLineFill", "WinSeparator", "VertSplit",
    "MiniDiffSignAdd", "MiniDiffSignChange", "MiniDiffSignDelete",
    "GitSignsAdd", "GitSignsChange", "GitSignsDelete",
    "DiagnosticSignError", "DiagnosticSignWarn", "DiagnosticSignInfo",
    "DiagnosticSignHint", "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer",
}) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg, hl.ctermbg = nil, nil
    vim.api.nvim_set_hl(0, group, hl)
end

vim.g.colors_name = "skwd"

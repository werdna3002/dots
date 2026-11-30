
return {
  'nvimdev/dashboard-nvim',
  event = 'VimEnter',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    local db = require('dashboard')

    db.setup({
      theme = 'doom',
      config = {
        header = vim.split(require("sprout").pick(), "\n"),
        center = {
          {
            icon = '  ',
            desc = 'Find File',
            shortcut = 'SPC f f',
            action = 'Telescope find_files',
          },
          {
            icon = '  ',
            desc = 'New File',
            shortcut = 'SPC f n',
            action = 'ene | startinsert',
          },
          {
            icon = '  ',
            desc = 'Find Text',
            shortcut = 'SPC f g',
            action = 'Telescope live_grep',
          },
          {
            icon = '  ',
            desc = 'Recent Files',
            shortcut = 'SPC f r',
            action = 'Telescope oldfiles',
          },
          {
            icon = '  ',
            desc = 'Quit',
            shortcut = 'SPC q',
            action = 'qa',
          },
        },
        footer = { "⚡ Neovim loaded successfully!" },
      },
    })
  end,
}

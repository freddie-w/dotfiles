vim.pack.add {
  'https://github.com/stevearc/oil.nvim',
}

require('oil').setup {
  view_options = {
    show_hidden = true,
  },
  keymaps = {
    ['<C-d>'] = 'actions.preview_scroll_down',
    ['<C-u>'] = 'actions.preview_scroll_up',
  },
}

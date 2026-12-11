require('iswap').setup{
    flash_style = false,
    move_cursor = true,
}

-- iswap registers the interactive <Plug>ISwapWith for repeat, so override it
-- with a mapping that repeats the same direction
for direction, key in pairs({ right = '],', left = '[,' }) do
    local plug = '<Plug>(swap-argument-' .. direction .. ')'
    vim.keymap.set('n', plug, function()
        require('iswap').iswap_with(direction)
        pcall(vim.fn['repeat#set'], vim.keycode(plug))
    end)
    vim.keymap.set('n', key, plug, { desc = 'Swap argument ' .. direction })
end

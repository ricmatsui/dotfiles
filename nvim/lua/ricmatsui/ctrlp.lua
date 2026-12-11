-- Terminal paste (Cmd-V / Ctrl-Shift-V in kitty) arrives as a bracketed paste,
-- which ctrlp's prompt doesn't handle. Route it to ctrlp's clipboard insert.
local paste = vim.paste

vim.paste = function(lines, phase)
  if vim.api.nvim_buf_get_name(0):match('ControlP$') then
    if phase == -1 or phase == 1 then
      vim.api.nvim_feedkeys(vim.keycode('<Insert>'), 'm', false)
    end
    return true
  end
  return paste(lines, phase)
end

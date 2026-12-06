---Keep the host terminal background in sync with the `Normal` highlight group.
---
---When the colorscheme runs transparent, `Normal` has no background and the terminal is asked
---to restore its own one, which is what makes a transparent Kitty (or any OSC 11 capable
---terminal) show through Neovim.

local M = {}

local AUGROUP = "LainDarkBackground"

---@type uv.uv_tty_t|nil
local tty = nil

---Colors last sent to the terminal, or nil while it still shows its own ones.
---
---@type string|nil
local synced = nil

---@type boolean
local registered = false

---Return the terminal writer, or nil when standard output is not a terminal.
---
---@return uv.uv_tty_t|nil
local function get_tty()
  if tty ~= nil then
    return tty
  end

  local uv = vim.uv or vim.loop

  -- Standard out may be a pipe or a file, in which case the escape sequences would end up in
  -- whatever is capturing Neovim rather than being interpreted by a terminal.
  if uv.guess_handle(1) ~= "tty" then
    return nil
  end

  local ok, handle = pcall(uv.new_tty, 1, false)
  if not ok or handle == nil then
    return nil
  end

  tty = handle
  return tty
end

---Whether the current terminal is Kitty.
---
---@return boolean
local function is_kitty()
  return vim.env.TERM == "xterm-kitty" or vim.env.KITTY_WINDOW_ID ~= nil
end

---Write a terminal sequence, wrapping it for tmux passthrough when needed.
---
---@param sequence string
---@return nil
local function write(sequence)
  local handle = get_tty()
  if handle == nil then
    return
  end

  if vim.env.TMUX then
    handle:write("\x1bPtmux;" .. sequence:gsub("\x1b", "\x1b\x1b") .. "\x1b\\")
  else
    handle:write(sequence)
  end
end

---Restore the background and foreground the terminal had before Neovim changed them.
---
---Does nothing when no color was sent, so a transparent setup never touches the terminal.
---
---@return nil
function M.reset()
  if synced == nil then
    return
  end
  synced = nil

  if is_kitty() and not vim.env.TMUX then
    write("\x1b]30101\x07")
    return
  end

  write("\x1b]110\x07")
  write("\x1b]111\x07")
end

---Send the current `Normal` colors to the terminal.
---
---@return nil
function M.update()
  -- Without a UI (`--headless`, `nvim -l`) nothing would be drawn over the changed colors.
  if #vim.api.nvim_list_uis() == 0 or get_tty() == nil then
    return
  end

  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  if normal.bg == nil then
    return M.reset()
  end

  local sequence = ("\x1b]11;#%06x\x07"):format(normal.bg)
  if normal.fg ~= nil then
    sequence = ("\x1b]10;#%06x\x07"):format(normal.fg) .. sequence
  end

  if sequence == synced then
    return
  end

  -- Saved only once: the Kitty stack is bounded, and repeated pushes would evict the original
  -- colors from it.
  if synced == nil and is_kitty() and not vim.env.TMUX then
    write("\x1b]30001\x07")
  end

  write(sequence)
  synced = sequence
end

---Register the autocommands keeping the terminal in sync, and sync it right away.
---
---Calling this more than once never stacks handlers.
---
---@return nil
function M.setup()
  if vim.fn.has("nvim-0.9") ~= 1 or get_tty() == nil then
    return
  end

  if not registered then
    local group = vim.api.nvim_create_augroup(AUGROUP, { clear = true })

    vim.api.nvim_create_autocmd({ "ColorScheme", "UIEnter", "VimResume" }, {
      group = group,
      callback = function()
        M.update()
      end,
    })

    vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
      group = group,
      callback = function()
        M.reset()
      end,
    })

    registered = true
  end

  M.update()
end

---Stop syncing and give the terminal its own colors back.
---
---@return nil
function M.disable()
  if registered then
    vim.api.nvim_create_augroup(AUGROUP, { clear = true })
    registered = false
  end

  M.reset()
end

return M

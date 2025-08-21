local Direction = require('smart-splits.types').Direction

local dir_keys = {
  [Direction.left] = 'Left',
  [Direction.right] = 'Right',
  [Direction.up] = 'Above',
  [Direction.down] = 'Below',
}

local function ghostty_exec(action)
  local cmd = string.format(
    'osascript -e \'tell application "Ghostty" to activate\' -e \'tell application "System Events" to tell process "Ghostty" to click menu item "Select Split %s" of menu 1 of menu item "Select Split" of menu "Window" of menu bar 1\'',
    action
  )
  local result = vim.fn.system(cmd)
  return vim.v.shell_error == 0, result
end

local function is_in_ghostty()
  -- Check if we're running in Ghostty by looking for TERM_PROGRAM
  return vim.env.TERM_PROGRAM == 'ghostty'
end

---@type SmartSplitsMultiplexer
local M = {} ---@diagnostic disable-line: missing-fields

M.type = 'ghostty'

function M.current_pane_id()
  -- Ghostty doesn't expose pane IDs via environment variables yet
  -- We'll return a dummy value to indicate we're in a session
  if is_in_ghostty() then
    return 1
  end
  return nil
end

function M.is_in_session()
  return is_in_ghostty()
end

function M.current_pane_is_zoomed()
  -- Ghostty doesn't currently expose zoom state
  -- We'll assume not zoomed for now
  return false
end

function M.current_pane_at_edge(direction)
  -- For now, we'll try to move and see if we actually moved
  -- This is a simplified implementation
  local current_id = M.current_pane_id()
  local success = M.next_pane(direction)
  if success then
    -- Try to move back
    local opposite = {
      [Direction.left] = Direction.right,
      [Direction.right] = Direction.left,
      [Direction.up] = Direction.down,
      [Direction.down] = Direction.up,
    }
    M.next_pane(opposite[direction])
    return false -- We were able to move, so not at edge
  end
  return true -- Couldn't move, so at edge
end

function M.next_pane(direction)
  if not M.is_in_session() then
    return false
  end

  local action = dir_keys[direction]
  if not action then
    return false
  end

  local success, _ = ghostty_exec(action)
  return success
end

function M.resize_pane(direction, amount)
  -- Ghostty doesn't currently support programmatic pane resizing
  -- We'll implement this when/if Ghostty adds support
  return false
end

function M.split_pane(direction, size)
  -- Ghostty doesn't currently support programmatic pane creation
  -- We'll implement this when/if Ghostty adds support
  return false
end

function M.on_init()
  -- Set a variable that could be used by Ghostty to know nvim is active
  -- This is a placeholder for when Ghostty supports this feature
end

function M.on_exit()
  -- Clean up any variables set on init
  -- This is a placeholder for when Ghostty supports this feature
end

return M

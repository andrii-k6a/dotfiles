-- Vim-style h/j/k/l versions of Rex's arrow-key pane shortcuts.
-- The arrow-key defaults keep working.

-- Focus a pane (default: alt+cmd+arrows)
rex.bind("alt+cmd+h", "pane.focus", { direction = "left" })
rex.bind("alt+cmd+j", "pane.focus", { direction = "down" })
rex.bind("alt+cmd+k", "pane.focus", { direction = "up" })
rex.bind("alt+cmd+l", "pane.focus", { direction = "right" })

-- Move a pane (default: alt+shift+cmd+arrows)
rex.bind("alt+shift+cmd+h", "pane.move", { direction = "left" })
rex.bind("alt+shift+cmd+j", "pane.move", { direction = "down" })
rex.bind("alt+shift+cmd+k", "pane.move", { direction = "up" })
rex.bind("alt+shift+cmd+l", "pane.move", { direction = "right" })

-- Split a pane (default: shift+cmd+arrows)
rex.bind("shift+cmd+h", "pane.split", { direction = "left" })
rex.bind("shift+cmd+j", "pane.split", { direction = "down" })
rex.bind("shift+cmd+k", "pane.split", { direction = "up" })
rex.bind("shift+cmd+l", "pane.split", { direction = "right" })

-- Project sessions, like tmx in tmux. cmd+o picks a project folder and
-- shift+cmd+o uses the focused pane's folder. Both switch to the session
-- named after the folder, and create it in that folder if it doesn't exist.
local home = os.getenv("HOME")
local max_picker_items = 2000 -- the most rex.ui.pick can show

-- Folders under ~/.config and ~/root/projects, shallowest first, without
-- hidden folders and build output. Returns at most max_picker_items folders
-- and the number found.
local function project_dirs()
  local r, err = rex.exec({
    "find", home .. "/.config", home .. "/root/projects", "-mindepth", "1",
    "(", "-name", ".*", "-o", "-name", "node_modules", "-o", "-name", "__pycache__",
    "-o", "-name", "venv", "-o", "-name", "build", "-o", "-name", "out",
    "-o", "-name", "target", "-o", "-name", "dist", ")", "-prune",
    "-o", "-type", "d", "-print",
  }, { timeout = 10 })
  if r == nil then error(err, 0) end
  if r.timed_out then error("listing project folders timed out", 0) end

  local dirs, depth = {}, {}
  for dir in r.stdout:gmatch("[^\n]+") do
    dirs[#dirs + 1] = dir
    depth[dir] = select(2, dir:gsub("/", ""))
  end
  table.sort(dirs, function(a, b)
    if depth[a] ~= depth[b] then return depth[a] < depth[b] end
    return a < b
  end)

  local found = #dirs
  for i = found, max_picker_items + 1, -1 do dirs[i] = nil end
  return dirs, found
end

local function find_session(label, window_label)
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  -- Check the usual name first, then look for sessions that were renamed.
  for _, same_name in ipairs({ true, false }) do
    for _, session in ipairs(list.sessions or {}) do
      if (session.label == label) == same_name then
        local r, inspect_err = rex.exec({ "rex", "session", "inspect", session.session_id, "--json" }, { timeout = 10 })
        if r == nil then error(inspect_err, 0) end
        if r.timed_out then error("inspecting session timed out", 0) end
        if not r.ok then error(r.stderr, 0) end
        local view, decode_err = rex.json.decode(r.stdout)
        if view == nil then error(decode_err, 0) end
        local window = view.windows and view.windows[1]
        if window and window.label == window_label then return session.session_id end
      end
    end
  end
end

local function open_folder_session(dir)
  -- Same session name as tmx: the folder name with dots replaced.
  local label = (dir:match("[^/]+$"):gsub("%.", "_"))
  local window_label = dir
  -- Rex's window label limit counts UTF-8 characters, not bytes.
  if #(dir:gsub("[\128-\191]", "")) > 128 then
    local r, err = rex.exec({ "shasum", "-a", "256", "-b" }, { stdin = dir, timeout = 10 })
    if r == nil then error(err, 0) end
    if r.timed_out then error("hashing folder path timed out", 0) end
    if not r.ok then error(r.stderr, 0) end
    local hash = r.stdout:match("^%x+")
    if hash == nil or #hash ~= 64 then error("invalid SHA-256 output", 0) end
    window_label = "sha256:" .. hash
  end

  local session_id = find_session(label, window_label)
  if session_id == nil then
    local created, err = rex.call("session.create", {
      label = label,
      initial_windows = { {
        window_label = window_label,
        layout = rex.layout.block{
          flavor = "com.superlogical.terminal.shell", options = { cwd = dir },
        },
      } },
    })
    if created == nil then error(err, 0) end
    session_id = created.session_id
  end
  rex.client.queue("session.select", { session_id = session_id })
end

rex.action{
  name  = "project_session",
  title = "Open Project Session…",
  run   = function(ctx, args)
    local dirs, found = project_dirs()
    local items = {}
    for _, dir in ipairs(dirs) do
      local shown = dir
      if dir:sub(1, #home) == home then shown = "~" .. dir:sub(#home + 1) end
      items[#items + 1] = {
        id = dir, title = dir:match("[^/]+$"), subtitle = shown, icon = "folder",
      }
    end

    local placeholder = "Filter projects"
    if found > #dirs then
      placeholder = placeholder .. " (" .. #dirs .. " shallowest of " .. found .. ")"
    end
    local dir, why, detail = rex.ui.pick{
      title = "Open project", placeholder = placeholder, items = items,
    }
    if dir == nil then
      if why == "cancelled" or why == "timeout" then return end
      error("project picker: " .. why .. (detail and (": " .. detail) or ""), 0)
    end
    open_folder_session(dir)
  end,
}

rex.action{
  name  = "folder_session",
  title = "Open Session for Current Folder",
  run   = function(ctx, args)
    if ctx.block_id == nil then error("no focused pane", 0) end
    local process, err = rex.block.call("com.superlogical.terminal", "process", {
      block_id = ctx.block_id,
    })
    if process == nil then error(err, 0) end
    local dir = process.foreground and process.foreground.cwd
    if dir == nil then error("can't tell the focused pane's folder", 0) end
    open_folder_session(dir)
  end,
}

rex.bind("cmd+o", "project_session")
rex.bind("shift+cmd+o", "folder_session")

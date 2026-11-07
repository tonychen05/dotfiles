------------------
-- WINDOW RULES --
------------------

-- General
-- Note: two match:class lines in hyprlang implied OR matching, which is invalid in Lua.
-- `.*` already matches everything including empty strings, so one pattern covers both.
hl.window_rule({
    name = "general",
    match = { class = ".*" },
    allows_input = true,
    suppress_event = "maximize",
})

-- Keep Zoom's home and meeting windows tiled; float its other windows.
hl.window_rule({
    name = "zoom-dialogs",
    match = {
        class = "zoom",
        initial_title = "negative:^(Zoom Workplace( - .*)?|Meeting|Zoom Meeting)$",
    },
    float = true,
    center = true,
})

-- shortcut: Zoom omits dialog parents; infer from focus until it supplies transient parents.
hl.on("window.open", function(window)
    if window.class ~= "zoom" or not window.floating then
        return
    end

    local parent = hl.get_active_window()
    if parent and parent.address == window.address then
        parent = hl.get_last_window()
    end
    if
        not parent or parent.class ~= "zoom" or parent.pid ~= window.pid
        or parent.workspace.id ~= window.workspace.id
    then
        return
    end

    local at, size, monitor = parent.at, parent.size, window.monitor
    local width, height = monitor.width / monitor.scale, monitor.height / monitor.scale
    if monitor.transform % 2 == 1 then
        width, height = height, width
    end
    hl.dispatch(hl.dsp.window.move({
        window = window,
        x = math.max(monitor.x, math.min(at.x + (size.x - window.size.x) / 2, monitor.x + width - window.size.x)),
        y = math.max(monitor.y, math.min(at.y + (size.y - window.size.y) / 2, monitor.y + height - window.size.y)),
    }))
end)

-- Pavucontrol floating
hl.window_rule({
    name = "pavucontrol-floating",
    match = { class = ".*org.pulseaudio.pavucontrol.*" },
    size = { 375, 570 },
    -- Positions window at the right edge, top of the monitor
    move = {
        "min(max(monitor_w*1,0),monitor_w-window_w)",
        "min(max(monitor_h*0,0),monitor_h-window_h)",
    },
    pin = true,
})

-- Discord floating
hl.window_rule({
    name = "discord-floating",
    match = { initial_title = ".*Discord.*" },
    float = true,
    size = { 1600, 1000 },
    center = true,
})

-- PulseUI
hl.window_rule({
    name = "pulseUI-rules",
    match = { class = "pulseUI" },
    size = { 300, 600 },
    center = true,
    allows_input = true,
})

-- Thunar File Explorer floating
hl.window_rule({
    name = "thunar-floating",
    match = { class = "thunar" },
    float = true,
    size = { 955, 590 },
})

-- Bitwarden floating
-- Note: matched on class, not title. The extension popup maps with
-- initialTitle "_crx_<id>" and only sets the real title ("Bitwarden")
-- a moment later via JS -- by then Hyprland's one-shot float rule has
-- already been evaluated and missed it. class is correct from map time.
hl.window_rule({
    name = "bitwarden-floating",
    match = { class = ".*nngceckbapebfimnlniiiahkandclblb.*" },
    float = true,
    -- Wayland gives windows no say in their own screen position, and
    -- Hyprland has no idea where inside the browser's toolbar the
    -- extension icon sits -- cursor position is the closest available
    -- proxy for "where this was invoked from". Clamped to stay on-screen.
    move = {
        "min(max(cursor_x-window_w/2,0),monitor_w-window_w)",
        "min(max(cursor_y-window_h/2,0),monitor_h-window_h)",
    },
})

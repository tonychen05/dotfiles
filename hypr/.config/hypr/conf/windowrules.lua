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

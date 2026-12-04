--- Window Rules ---

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})


hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})


hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})


hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})


hl.window_rule({
    name = "focus-vlc",
    match = { class = "^(vlc)$" },
    render_unfocused = true
})


hl.window_rule({
    match = { class = "steam" },
    rounding = 10
})


hl.window_rule({
    match = {
        class = "steam",
        title = "Friends List"
    },
    float = true
})

hl.layer_rule({
    match = {
        namespace = "selection"
    },
    no_anim = true
})

hl.window_rule({
    name = "kitty-opacity",
    match = { class = "^(kitty)$" },
    opacity = "0.90",
})

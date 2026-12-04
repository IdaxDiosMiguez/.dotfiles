--- General Configuration ---

hl.config({

    general = {

        --- Window ---

        gaps_in = 5,
        gaps_out = 10,


        --- Border ---

        border_size = 0,

        col = {
            active_border   = { colors = {"rgba(1b1b1bff)"}},
            inactive_border = { colors = {"rgba(00000000)"}},
        },

        resize_on_border = true,


        --- Layout ---

        allow_tearing = false,
        layout = "dwindle",
    },


    decoration = {

        --- Window Border --- #

        rounding = 18,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 1.0,


        --- Window Shadow ---

        shadow = {
            enabled = false,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },


        --- Window Blur ---

        blur =  {
            enabled = true,
            size = 1,
            passes = 2,
            ignore_opacity = true,
            new_optimizations = true,
            special = false,
            popups = true,
            xray = true,
            vibrancy = 0.1696,
        },

    },


    animations = {
        enabled = true,
    },


    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = false,
    },


    input = {
        kb_layout  = "us",
        numlock_by_default = true,

        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "flat",

        touchpad = {
            natural_scroll = false,
        },
    },


    cursor = {
        no_warps = true,
        no_hardware_cursors = true,
    },


    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = false,
    },

})


--- Animations ---

-- Curves & Springs
hl.curve("bounce",     { type = "spring", mass = 0.8, stiffness = 320, dampening = 20 })
hl.curve("overshoot",  { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.08} } })
hl.curve("smoothOut",  { type = "bezier", points = { {0.25, 1},   {0.5, 1}     } })
hl.curve("quickSnap",  { type = "bezier", points = { {0.2, 0.8},  {0.2, 1}     } })

-- Window Animations
hl.animation({ leaf = "global",        enabled = true,  speed = 8,    bezier = "smoothOut" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 3.5,  spring = "bounce" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 2.0,  bezier = "overshoot",  style = "popin 84%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.8,  bezier = "smoothOut",  style = "popin 88%" })
hl.animation({ leaf = "windowsMove",   enabled = true,  speed = 3.5,  spring = "bounce" })

-- Fade & Layers
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.5,  bezier = "smoothOut" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.5,  bezier = "smoothOut" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 2.0,  bezier = "smoothOut" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 2.5,  bezier = "overshoot",  style = "popin 80%" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.8,  bezier = "smoothOut",  style = "popin 90%" })

-- Workspaces (Slide & Fade simultaneously)
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 4.5,  bezier = "smoothOut"})
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 5.0,  bezier = "smoothOut"})
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 5.0,  bezier = "smoothOut"})

-- Borders & Zoom
hl.animation({ leaf = "border",        enabled = true,  speed = 6.0,  bezier = "quickSnap" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 5.0,  bezier = "overshoot" })
local style = require("modules.style")

hl.config({
    input = {
        kb_layout = "us,gb",
        repeat_rate = 35,
        repeat_delay = 190,
        follow_mouse = 2,
        float_switch_override_focus = 2,
        touchpad = {
            natural_scroll = false,
        },
    },

    general = {
        gaps_in = 4,
        gaps_out = 7,
        border_size = 2,
        col = {
            active_border = style.primary,
        },
        layout = "master",
        resize_on_border = true,
        allow_tearing = false,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = style.secondary,
    },

    master = {
        mfact = 0.50,
    },

    decoration = {
        rounding = 1,
        blur = {
            enabled = true,
            passes = 3,
            xray = true,
        },
        shadow = {
            enabled = true,
        },
    },

    animations = { enabled = true },
})

-- Isolated nested compositor for lock-screen and launcher QA. Never the login config.
hl.env("XDG_CURRENT_DESKTOP", "SAKURA-QA")
hl.config({
    general = { gaps_in = 0, gaps_out = 0, border_size = 0 },
    decoration = { rounding = 0 },
    animations = { enabled = false },
    misc = { disable_hyprland_logo = true, force_default_wallpaper = -1, background_color = "#101014" },
    ecosystem = { no_donation_nag = true },
    input = { kb_layout = "us" }
})
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

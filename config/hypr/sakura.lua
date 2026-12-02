-- SAKURA NO KEN · native Hyprland 0.57 Lua API.
-- Loaded after HyprMod so its generated file remains independently editable.
-- Input, monitor routing, dispatchers and user bindings stay in hyprland.lua.
hl.env("SAKURA_NO_KEN", "1")
hl.env("STARSHIP_CONFIG", os.getenv("HOME") .. "/.config/sakura/starship.toml")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("HYPRCURSOR_THEME", "Adwaita")

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        allow_tearing = false,
        col = {
            active_border = { colors = { "#F2A7B5", "#8CCBB5", "#D5B77A" }, angle = 35 },
            inactive_border = "#3A4244"
        }
    },
    decoration = {
        rounding = 16,
        rounding_power = 2.5,
        active_opacity = 1.0,
        inactive_opacity = 0.98,
        shadow = {
            enabled = true,
            range = 24,
            render_power = 3,
            color = "#00000088"
        },
        blur = {
            enabled = true,
            size = 12,
            passes = 3,
            new_optimizations = true,
            variant = "acrylic",
            acrylic = {
                refraction = 10.0,
                bulb = 24.0,
                clarity = 0.12,
                aberration = 0.006,
                tint = "#F2A7B50A"
            },
            brightness = 1.0,
            contrast = 0.95,
            noise = 0.008,
            vibrancy = 0.12,
            popups = true,
            popups_ignorealpha = 0.2,
            xray = false
        }
    },
    misc = {
        disable_hyprland_logo = true,
        background_color = "#101014"
    }
})

hl.curve("sakuraOut", { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("sakuraIn", { type = "bezier", points = { {0.4, 0}, {1, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3.8, bezier = "sakuraOut", style = "popin 96%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.0, bezier = "sakuraIn", style = "popin 98%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "sakuraOut" })
hl.animation({ leaf = "border", enabled = true, speed = 3.0, bezier = "sakuraOut" })
-- A static gradient avoids a continuous border animation at idle.
hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.6, bezier = "sakuraOut", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 3.6, bezier = "sakuraOut", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.6, bezier = "sakuraOut", style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.8, bezier = "sakuraOut", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.6, bezier = "sakuraIn", style = "fade" })

for _, namespace in ipairs({ "waybar", "wofi", "swaync-control-center", "swaync-notification-window" }) do
    hl.layer_rule({
        name = "sakura-" .. namespace,
        match = { namespace = namespace },
        blur = true,
        blur_popups = true,
        ignore_alpha = 0.2
    })
end

-- Terminals supply background alpha themselves, keeping glyphs fully opaque.
hl.window_rule({
    name = "sakura-terminal-glass",
    match = { class = "^(kitty|sakura-btop|Alacritty|alacritty)$" },
    opacity = "1.0 override 1.0 override",
    no_blur = false
})

-- Thunar glass: absolute opacity keeps this independent of global opacity.
hl.window_rule({
    name = "sakura-thunar-glass",
    match = { class = "^(org\\.xfce\\.Thunar|[Tt]hunar)$" },
    opacity = "0.86 override 0.82 override",
    no_blur = false
})

-- Brave Origin glass, matching the Thunar translucency.
hl.window_rule({
    name = "sakura-brave-origin-glass",
    match = { class = "^brave-origin$" },
    opacity = "0.95 override 0.97 override",
    no_blur = false
})

-- Firefox uses the same glass opacity as Brave; Thunar's rule stays separate.
hl.window_rule({
    name = "sakura-firefox-glass",
    match = { class = "^([Ff]irefox(-.*)?|org\\.mozilla\\.firefox)$" },
    opacity = "0.95 override 0.97 override",
    no_blur = false
})

-- Sakura panels, shortcuts and optional desktop mood overrides.
require("sakura-shell")

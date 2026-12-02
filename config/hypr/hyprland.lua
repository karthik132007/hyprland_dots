-- ~/.config/hypr/hyprland.lua
-- HYPRLAND LUA CONFIG (corrected per Hyprland 0.55+ wiki)

-- Require external color configurations
local colors = require("colors")

local terminal = "kitty"
local fileManager = "@HOME@/.config/sakura/bin/run thunar"
local browser = "brave-origin"
local menu = "@HOME@/.config/sakura/bin/launch"
local mainMod = "SUPER"

-- Environment Variables (hl.env BEFORE hl.config, per wiki)
hl.env("BROWSER", browser)
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots")
hl.env("GRIM_DEFAULT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots")

-- Core Configuration
hl.config({
    xwayland = {
        force_zero_scaling = true
    },
    general = {
        gaps_in = 5,
        gaps_out = 12,
        border_size = 3,
        col = {
            active_border = { colors = { colors.mauve, colors.blue }, angle = 45 },
            inactive_border = colors.surface0
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle"
    },
    decoration = {
        rounding = 12,
        rounding_power = 2.5,
        active_opacity = 0.94,
        inactive_opacity = 0.88,
        shadow = {
            enabled = true,
            range = 12,
            render_power = 3,
            color = colors.crust
        },
        blur = {
            enabled = true,
            size = 10,
            passes = 3,
            new_optimizations = true,
            vibrancy = 0.25,
            xray = true
        }
    },
    animations = {
        enabled = true
    },
    dwindle = {
        preserve_split = true
    },
    master = {
        new_status = "master"
    },
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo = false,
        background_color = colors.base
    },
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0,
        -- Keep natural scrolling on mice (also set per-device below)
        natural_scroll = true,

        touchpad = {
            natural_scroll = true
        }
    }
})

-- Animation Curves (Bezier definitions via hl.curve)
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},   {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1} } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1} } })

-- Animation Tree (via hl.animation)
hl.animation({ leaf = "global",         enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",         enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",        enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",      enabled = true, speed = 4.1,  bezier = "easeOutQuint",   style = "popin 87%" })
hl.animation({ leaf = "windowsOut",     enabled = true, speed = 1.49, bezier = "linear",         style = "popin 87%" })
hl.animation({ leaf = "fadeIn",         enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",        enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",           enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",         enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",       enabled = true, speed = 4,    bezier = "easeOutQuint",   style = "fade" })
hl.animation({ leaf = "layersOut",      enabled = true, speed = 1.5,  bezier = "linear",         style = "fade" })
hl.animation({ leaf = "fadeLayersIn",   enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut",  enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",     enabled = true, speed = 1.94, bezier = "almostLinear",   style = "fade" })
hl.animation({ leaf = "workspacesIn",   enabled = true, speed = 1.21, bezier = "almostLinear",   style = "fade" })
hl.animation({ leaf = "workspacesOut",  enabled = true, speed = 1.94, bezier = "almostLinear",   style = "fade" })
hl.animation({ leaf = "zoomFactor",     enabled = true, speed = 7,    bezier = "quick" })

-- Monitor configuration
hl.monitor({
    output = "eDP-1",
    mode = "preferred",
    position = "auto",
    scale = 1
})

-- Workspace Rules
-- Odd workspaces -> built-in display (eDP-1) with reduced outer gaps for laptop screen
hl.workspace_rule({ workspace = "1", monitor = "eDP-1" , default = true, gaps_out = 10 })
hl.workspace_rule({ workspace = "3", monitor = "eDP-1", gaps_out = 10  })
hl.workspace_rule({ workspace = "5", monitor = "eDP-1", gaps_out = 10  })
hl.workspace_rule({ workspace = "7", monitor = "eDP-1", gaps_out = 10  })
hl.workspace_rule({ workspace = "9", monitor = "eDP-1", gaps_out = 10  })

-- Even workspaces -> external display (HDMI-A-1)
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1" , default = true })
hl.workspace_rule({ workspace = "4", monitor = "HDMI-A-1"  })
hl.workspace_rule({ workspace = "6", monitor = "HDMI-A-1"  })
hl.workspace_rule({ workspace = "8", monitor = "HDMI-A-1"  })
hl.workspace_rule({ workspace = "10", monitor = "HDMI-A-1"  })

-- Layer Rules (glass blur for Waybar — needs translucent CSS to show)
hl.layer_rule({ match = { namespace = "waybar" }, blur = true, ignore_alpha = 0.2 })

-- Device Overrides

-- External USB mouse
hl.device({
    name = "usb-optical-mouse-",
    natural_scroll = true,
    scroll_factor = 1.0
})

-- Wireless mouse (current primary mouse)
hl.device({
    name = "hs6209-2.4g-wireless-receiver-mouse",
    natural_scroll = true
})

-- Touchpad
hl.device({
    name = "syna32ac:00-06cb:cd50-touchpad",
    natural_scroll = true,
    scroll_factor = 1.0
})

-- Synaptics pointing stick / mouse
hl.device({
    name = "syna32ac:00-06cb:cd50-mouse",
    natural_scroll = true,
    scroll_factor = 1.0
})

-- Example mouse (kept from your config)
hl.device({
    name = "epic-mouse-v1",
    natural_scroll = true,
    sensitivity = -0.5
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Autostart Programs (Executes once when Hyprland loads)[cite: 1]
hl.on("hyprland.start", function()
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("xdg-settings set default-web-browser brave-origin-beta.desktop")
    -- skwd owns the wallpaper; do not start a competing hyprpaper instance.
    hl.exec_cmd("@HOME@/.config/sakura/bin/run waybar")
    hl.exec_cmd("@HOME@/.config/sakura/bin/run swaync")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    hl.exec_cmd("kwalletd6")
    hl.exec_cmd("copyq --start-server")
    -- hypridle disabled per user request (2026-10-05): no sleep/lock on inactivity
    -- hl.exec_cmd("hypridle")
    hl.exec_cmd("@HOME@/.config/sakura/bin/start-wallpaper")
    hl.exec_cmd("hyprpolkitagent")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
end)

-- Standard Keybindings
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/lock"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("skwd-wall-v2"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(menu))

-- Notifications (swaync — minimal, easy dismiss)
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -C -sw"))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("swaync-client -d -sw"))

-- Workspace Switching with Arrow Keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ workspace = "e+1" }))

-- Workspace Keybindings (native dispatchers)
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. tostring(i), hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind(mainMod .. " + SHIFT + " .. tostring(i), hl.dsp.window.move({ workspace = tostring(i) }))
end
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = "10" }))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = "10" }))

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse Integrations (native dispatchers)
hl.bind("SUPER + mouse:272",       hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + CTRL + mouse:272", hl.dsp.window.resize(), { mouse = true })

-- Repeating and Locked Media Binds
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control volume up"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control volume down"), { repeating = true, locked = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control volume mute"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control mic mute"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control brightness up"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("@HOME@/.config/sakura/bin/control brightness down"), { repeating = true, locked = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd('hyprshot -m window -o "$HOME/Pictures/Screenshots"'))
hl.bind("PRINT", hl.dsp.exec_cmd('hyprshot -m region -o "$HOME/Pictures/Screenshots"'))

-- Window Rules & Layer Rules[cite: 1]
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize"
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false
    },
    no_focus = true
})

hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true
})

hl.layer_rule({
    name = "swaync-blur",
    match = { namespace = "^swaync$" },
    blur = true,
    ignore_alpha = 1
})

-- HyprMod managed settings
require("hyprland-gui")

-- SAKURA NO KEN visual layer (after generated HyprMod overrides).
require("sakura")

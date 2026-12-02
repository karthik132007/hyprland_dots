-- Additive desktop features. All existing key combinations are preserved.
local bin = os.getenv("HOME") .. "/.config/sakura/bin/"
hl.on("hyprland.start", function() hl.exec_cmd(bin .. "shell-start >> " .. os.getenv("HOME") .. "/.config/sakura/logs/shell.log 2>&1") end)
hl.bind("SUPER + TAB", hl.dsp.exec_cmd(bin .. "panel overview"))
hl.bind("SUPER + D", hl.dsp.exec_cmd(bin .. "panel dashboard"))
hl.bind("SUPER + ALT + V", hl.dsp.exec_cmd(bin .. "panel clipboard"))
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd(bin .. "panel moods"))
hl.layer_rule({
    name = "sakura-desktop-panels",
    match = { namespace = "^sakura-(panels|osd)$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.4
})
dofile(os.getenv("HOME") .. "/.config/sakura/moods/current.lua")

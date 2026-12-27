-- Hyprland 0.57+ Lua config for Bioma (Genoma Rust + Luau living desktop shell)

local BIOMA = "/home/ryperil/.local/share/bioma"

-- ---- Hardware Monitors + Off-Screen AI-SANDBOX ----
hl.monitor({ output = "eDP-1",  mode = "1920x1080@180", position = "0x0",        scale = 1 })
hl.monitor({ output = "LVDS-1", mode = "1366x768@60",   position = "0x0",        scale = 1 })
hl.monitor({ output = "desc:Toshiba America Info Systems Inc TOSHIBA-TV 0x01010101", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "DP-1",   mode = "1920x1080@60",  position = "auto",       scale = 1, mirror = "LVDS-1" })
hl.monitor({ output = "DP-2",   mode = "1920x1080@60",  position = "auto",       scale = 1, mirror = "LVDS-1" })
hl.monitor({ output = "AI-SANDBOX", mode = "1920x1080@60", position = "10000x10000", scale = 1 })
hl.workspace_rule({ workspace = "99", monitor = "AI-SANDBOX", default = true })

-- ---- Environment ----
hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

-- ---- Visuals, Input & CachyOS/Sober Gaming Frame Pacing ----
hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 10,
        border_size = 1,
        col = {
            active_border = "rgba(6EE7A688)",
            inactive_border = "rgba(ffffff14)",
        },
        layout = "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = 12,
        blur = {
            enabled = true,
            xray = false,
            size = 8,
            passes = 3,
            new_optimizations = true,
        },
        shadow = {
            enabled = true,
            range = 16,
            render_power = 3,
            color = "rgba(00000044)",
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    input = {
        kb_layout = "us",
        kb_options = "",
        repeat_rate = 50,
        repeat_delay = 250,
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
        },
    },
    misc = {
        vrr = 2,
        render_unfocused_fps = 60,
        on_focus_under_fullscreen = 2,
        anr_missed_pings = 20,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
    render = {
        direct_scanout = 2,
    },
})

hl.device({
    name = "elan0524:00-04f3:3215-touchpad",
    natural_scroll = true,
})

hl.curve("organic", { type = "bezier", points = { { 0.22, 1 }, { 0.36, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "organic", style = "popin 88%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "organic" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "organic", style = "slide" })

-- ---- Autostart ----
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd(BIOMA .. "/scripts/bioma")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("udiskie")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-- ---- Compositor Window & Workspace Keybinds ----
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("dolphin"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("ALT + Tab", hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))

-- Tap Super alone -> Bioma launcher (alongside Super+Space from bioma-binds)
hl.bind("SUPER + Super_L", hl.dsp.exec_cmd(BIOMA .. "/scripts/ipc cell toggle launcher"), { release = true })

-- Focus & Move
hl.bind("SUPER + Left",  hl.dsp.focus({ direction = "l" }))
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "r" }))
hl.bind("SUPER + Up",    hl.dsp.focus({ direction = "u" }))
hl.bind("SUPER + Down",  hl.dsp.focus({ direction = "d" }))
hl.bind("SUPER + SHIFT + Left",  hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + Right", hl.dsp.window.move({ direction = "r" }))
hl.bind("SUPER + SHIFT + Up",    hl.dsp.window.move({ direction = "u" }))
hl.bind("SUPER + SHIFT + Down",  hl.dsp.window.move({ direction = "d" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces 1..10 (Alt+1..0 stays free for Zen Browser tabs)
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Special Workspaces: Discord/ZapZap (Super+D), Spotify (Super+M), Scratch (Super+S)
hl.bind("SUPER + D", hl.dsp.workspace.toggle_special("communication"))
hl.bind("SUPER + SHIFT + D", hl.dsp.window.move({ workspace = "special:communication" }))
hl.bind("SUPER + M", function()
    if #hl.get_windows({ class = "Spotify" }) > 0 then
        hl.dispatch(hl.dsp.workspace.toggle_special("spotify"))
    else
        hl.exec_cmd("spotify")
    end
end)
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Personal Media, Brightness, OCR & Autoclicker
hl.bind("SUPER + SHIFT + Space", hl.dsp.exec_cmd("playerctl --player=spotify,%any,mpv play-pause"), { locked = true })
hl.bind("SUPER + SHIFT + B",     hl.dsp.exec_cmd("playerctl --player=spotify,%any,mpv previous"),   { locked = true })
hl.bind("SUPER + SHIFT + N",     hl.dsp.exec_cmd("playerctl --player=spotify,%any,mpv next"),       { locked = true })
hl.bind("XF86Calculator", hl.dsp.exec_cmd(BIOMA .. "/scripts/key brightness-up"),   { locked = true, repeating = true })
hl.bind("XF86Explorer",   hl.dsp.exec_cmd(BIOMA .. "/scripts/key brightness-down"), { locked = true, repeating = true })
hl.bind("XF86MyComputer", hl.dsp.exec_cmd(BIOMA .. "/scripts/key brightness-down"), { locked = true, repeating = true })
hl.bind("SUPER + SHIFT + T", hl.dsp.exec_cmd("/home/ryperil/.local/bin/ocr-shot"))
hl.bind("Page_Up",           hl.dsp.exec_cmd("/home/ryperil/.local/bin/autoclicker"))

-- ---- Gaming & Communication Window Rules ----
hl.window_rule({
    name      = "comm-special-workspace",
    match     = { class = "(?i)^(discord|vesktop|zapzap|com\\.rtosta\\.zapzap)$" },
    workspace = "special:communication",
})
hl.window_rule({
    name      = "spotify-special-workspace",
    match     = { class = "^(Spotify)$" },
    workspace = "special:spotify",
})
hl.window_rule({
    name             = "games-keep-rendering-unfocused",
    match            = { class = "(?i)^(steam_app_.*|steam_proton|.*\\.exe.*|sober|org\\.vinegarhq\\.Sober|gamescope|lutris|heroic|wine|Wine|net\\.lutris\\..*|com\\.heroicgameslauncher\\..*|nadare|io\\.github\\.frostlinuxdev\\.Nadare)$" },
    render_unfocused = true,
    idle_inhibit     = "always",
})
hl.window_rule({
    name   = "game-webviews-float",
    match  = { title = "(?i).*(ZFGameBrowser|KRSDK|GRYPHLINK|WebView|HoYo|Account.*Login|Event.*Web).*" },
    float  = true,
    center = true,
})
hl.window_rule({
    name     = "fischflow-overlay-float",
    match    = { class = "^(python3|main\\.py)$", title = "^main\\.py$" },
    float    = true,
    pin      = true,
    no_focus = true,
})
hl.window_rule({
    name  = "fischflow-gui-float",
    match = { title = "^FischFlow.*" },
    float = true,
})

require("bioma-rules")

require("bioma-binds")

require("bioma-blur")

require("bioma-cursor")

-- For Bioma Color templates
require("bioma").apply_theme()

-- Lightweight iGPU override (applied after bioma.apply_theme so 180Hz stays snappy)
hl.config({
    decoration = {
        blur = {
            enabled = true,
            passes = 1,
            size = 3,
        },
        shadow = {
            enabled = false,
        },
    },
})

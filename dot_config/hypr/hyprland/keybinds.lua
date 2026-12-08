local vars = require("hyprland.vars")

local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "wofi --show drun --show-icons --allow-images"
local mainMod     = "SUPER"

local function laptop_panel_config()
    if vars.is_work_laptop then
        return { output = "eDP-1", disabled = false, mode = "1920x1200@60", position = "0x0", scale = 1 }
    end

    return { output = "eDP-1", disabled = false, mode = "highres", position = "auto", scale = 1 }
end

local function has_external_monitor()
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.name ~= "eDP-1" then
            return true
        end
    end

    return false
end

local function enable_laptop_panel()
    hl.monitor(laptop_panel_config())
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "enable", monitor = "eDP-1" }))
        hl.exec_cmd("brightnessctl -r || true")
    end, { timeout = 200, type = "oneshot" })
end

local function disable_laptop_panel()
    if has_external_monitor() then
        hl.monitor({ output = "eDP-1", disabled = true })
    end
end

hl.bind("switch:on:Lid Switch",  disable_laptop_panel, { locked = true })
hl.bind("switch:off:Lid Switch", enable_laptop_panel,  { locked = true })
hl.bind(mainMod .. " + SHIFT + R", enable_laptop_panel, { locked = true })
hl.bind("XF86Display", enable_laptop_panel, { locked = true })

-- Applications
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", function()
    local w = hl.get_active_window()
    if w and w.class == "clipse" then
        hl.exec_cmd("kill " .. w.pid)
    else
        hl.dispatch(hl.dsp.window.close())
    end
end)
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("wlogout --column-spacing 12 --row-spacing 12"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("pkill wofi || " .. menu))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(terminal .. " --class clipse -e clipse"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("set-wallpaper"))
if vars.is_home_laptop then
    hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("super_b"))
end

-- Window management
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", function()
    local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not ws then return end
    local msgs = { dwindle = "togglesplit", master = "swapwithmaster", scrolling = "swapcol r" }
    if msgs[ws.tiled_layout] then hl.dispatch(hl.dsp.layout(msgs[ws.tiled_layout])) end
end)

-- Focus
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Workspaces (AZERTY layout keys)
local wsKeys = { "ampersand", "eacute", "quotedbl", "apostrophe", "parenleft", "minus", "egrave", "underscore", "ccedilla", "agrave" }
for i, key in ipairs(wsKeys) do
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Dictation (hyprwhspr, external_bindings = true in ~/.config/hyprwhspr/config.json)
-- Push-to-talk: hold to record, release to transcribe (recording_mode = "push_to_talk").
-- Writes straight to the control FIFO to avoid the CLI's Python startup delay.
local ptt = 'echo %s > "$XDG_RUNTIME_DIR/hyprwhspr/recording_control"'
-- Remember the window dictation started in: hyprwhspr's post_transcription_hook
-- (~/.local/bin/dictation-refocus) focuses it back before pasting
local runtime = (os.getenv("XDG_RUNTIME_DIR") or "") .. "/hyprwhspr/"
local function dictate(cmd)
    return function()
        -- A stray second press event often comes with the key release; while a
        -- recording runs (recording_status exists) keep the window noted at start
        local busy = io.open(runtime .. "recording_status", "r")
        if busy then
            busy:close()
        else
            local w = hl.get_active_window()
            local f = io.open(runtime .. "dictation_target", "w")
            if f then
                f:write(w and w.address or "")
                f:close()
            end
        end
        hl.exec_cmd(ptt:format(cmd))
    end
end
hl.bind(mainMod .. " + D",         dictate("start"),                        { description = "Speech-to-text (fr)" })
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd(ptt:format("release")),  { release = true })
hl.bind(mainMod .. " + SHIFT + D", dictate("start:en"),                     { description = "Speech-to-text (en)" })
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(ptt:format("release")),  { release = true })

-- Mouse workspace scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse window control
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio / media
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pactl -- set-sink-volume @DEFAULT_SINK@ -10%"),   { locked = true })
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pactl -- set-sink-volume @DEFAULT_SINK@ +10%"),   { locked = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("pactl -- set-sink-mute @DEFAULT_SINK@ toggle"),   { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("pactl -- set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"),                           { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s +10%"),                           { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

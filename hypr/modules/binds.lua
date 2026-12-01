-- Application and window bindings.
local programs = require("modules.programs")
local mainMod = "SUPER"

-- Screenshot.
hl.bind("Print", hl.dsp.exec_cmd("qs ipc call screenshot selectAndCopy"))

-- Notification center.
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs ipc call notifications toggle"))

-- Applications.
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(programs.browser))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(programs.fileManager))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("luciole"))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(programs.menu))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("qs ipc call launcher clipboard"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(programs.editor))

-- Window management.
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + G", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("pkill qs; sleep 0.2; qs &"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))

-- Focus navigation.
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Window navigation.
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Window resizing.
hl.bind(mainMod .. " + CTRL + left", function()
    hl.dispatch(hl.dsp.window.resize({ x = -10, y = 0, relative = true }))
end, { repeating = true })

hl.bind(mainMod .. " + CTRL + right", function()
    hl.dispatch(hl.dsp.window.resize({ x = 10, y = 0, relative = true }))
end, { repeating = true })

hl.bind(mainMod .. " + CTRL + up", function()
    hl.dispatch(hl.dsp.window.resize({ x = 0, y = -10, relative = true }))
end, { repeating = true })

hl.bind(mainMod .. " + CTRL + down", function()
    hl.dispatch(hl.dsp.window.resize({ x = 0, y = 10, relative = true }))
end, { repeating = true })


-- Workspace navigation.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad window rules and keybindings.
local scratchpads = {
    { key = "M", name = "spotify", command = "spotify" },
    { key = "D", name = "discord", command = "discord" },
    { key = "S", name = "terminal" },
}

local scratchpadPrograms = {}

for _, pad in ipairs(scratchpads) do
    hl.bind(
        mainMod .. " + " .. pad.key,
        hl.dsp.workspace.toggle_special(pad.name)
    )

    hl.bind(
        mainMod .. " + SHIFT + " .. pad.key,
        hl.dsp.window.move({
            workspace = "special:" .. pad.name,
        })
    )

    if pad.command then
        scratchpadPrograms["special:" .. pad.name] = pad.command
    end
end

hl.on("workspace.created", function(ws)
    local command = scratchpadPrograms[ws.addressable_name]

    if command and ws.is_empty then
        hl.exec_cmd(command, {
            workspace = ws.addressable_name .. " silent",
        })
    end
end)


-- Mouse actions.
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio and brightness controls.
hl.bind(mainMod .. " + tab", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Media controls.
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

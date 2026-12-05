local terminal = "ghostty"
local fileManager = "nautilus"
local menu = "rofi -show drun"
local browser = "brave --enable-features=UseOzonePlatform --ozone-platform=wayland"
local passmanager = "1password --quick-access"

local mainMod = "SUPER"

local function key(mods, k)
  return mods .. " + " .. k
end

local mod = mainMod
local modShift = mainMod .. " + SHIFT"
local modCtrl = mainMod .. " + CTRL"

-- Application launchers
hl.bind(key(mod, "RETURN"), hl.dsp.exec_cmd(terminal))
hl.bind(key(modShift, "RETURN"), hl.dsp.exec_cmd(browser))
hl.bind(key(modShift, "N"), hl.dsp.exec_cmd(fileManager))
hl.bind(key(mod, "SPACE"), hl.dsp.exec_cmd(menu))
hl.bind(key(mod, "Q"), hl.dsp.exec_cmd(passmanager))

-- Window management
hl.bind(key(modShift, "Q"), hl.dsp.window.close())
hl.bind(key(modShift, "E"), hl.dsp.exec_cmd("wlogout"))
hl.bind(key(modShift, "F"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key(mod, "P"), hl.dsp.window.pseudo())
hl.bind(key(mod, "T"), hl.dsp.layout("togglesplit"))
hl.bind(key(mod, "F"), hl.dsp.window.fullscreen())
hl.bind(key(mod, "ESCAPE"), hl.dsp.exec_cmd("hyprlock"))

-- Screenshots
hl.bind(key(mod, "Print"), hl.dsp.exec_cmd("hyprshot -m window -o ~/Pictures/Screenshots/ -f screenshot_win_$(date +'%Y-%m-%d_%H-%M-%S').png"))
hl.bind(key(modShift, "Print"), hl.dsp.exec_cmd("hyprshot -m region -o ~/Pictures/Screenshots/ -f screenshot_region_$(date +'%Y-%m-%d_%H-%M-%S').png"))
hl.bind(key(modCtrl, "Print"), hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))

-- Focus movement
hl.bind(key(mod, "H"), hl.dsp.focus({ direction = "left" }))
hl.bind(key(mod, "L"), hl.dsp.focus({ direction = "right" }))
hl.bind(key(mod, "K"), hl.dsp.focus({ direction = "up" }))
hl.bind(key(mod, "J"), hl.dsp.focus({ direction = "down" }))

-- Workspace switching and moving windows to workspaces
for i = 1, 10 do
  local k = tostring(i % 10)
  hl.bind(key(mod, k), hl.dsp.focus({ workspace = i }))
  hl.bind(key(modShift, k), hl.dsp.window.move({ workspace = i }))
end
hl.bind(key(modCtrl, "h"), hl.dsp.focus({ workspace = "e-1" }))
hl.bind(key(modCtrl, "l"), hl.dsp.focus({ workspace = "e+1" }))

-- Move window on workspace
hl.bind(key(modShift, "h"), hl.dsp.window.move({ direction = "left" }))
hl.bind(key(modShift, "j"), hl.dsp.window.move({ direction = "down" }))
hl.bind(key(modShift, "k"), hl.dsp.window.move({ direction = "up" }))
hl.bind(key(modShift, "l"), hl.dsp.window.move({ direction = "right" }))

-- Special workspace (scratchpad)
hl.bind(key(mod, "S"), hl.dsp.workspace.toggle_special("magic"))
hl.bind(key(modShift, "S"), hl.dsp.window.move({ workspace = "special:magic" }))

-- Mouse workspace switching
hl.bind(key(mod, "mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key(mod, "mouse_up"), hl.dsp.focus({ workspace = "e-1" }))

-- Resize submap
hl.bind(key(mod, "R"), hl.dsp.submap("resize"))

-- Repeatable media and brightness binds
local repeatLocked = { repeating = true, locked = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), repeatLocked)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), repeatLocked)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), repeatLocked)
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), repeatLocked)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), repeatLocked)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), repeatLocked)

-- Locked player binds
local locked = { locked = true }
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), locked)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), locked)

-- Mouse binds
hl.bind(key(mod, "mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(key(mod, "mouse:273"), hl.dsp.window.resize(), { mouse = true })

hl.define_submap("resize", function()
  hl.bind("l", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
  hl.bind("h", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
  hl.bind("k", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
  hl.bind("j", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
  hl.bind("escape", hl.dsp.submap("reset"))
end)

-- Monitors
hl.monitor({ output = "desc:Dell Inc. DELL U3219Q 38RYXV2", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "desc:Samsung Display Corp. 0x419F", mode = "preferred", position = "970x2160", scale = 1.5 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Environment
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("GTK_THEME", "@gtkTheme@")

-- Pywal colours
local wal = {}
local walFile = io.open(os.getenv("HOME") .. "/.cache/wal/colors-hyprland.conf", "r")
if walFile then
  for line in walFile:lines() do
    local name, hex = line:match("^%$(%w+)%s*=%s*rgb%((%x+)%)")
    if name then
      wal[name] = "rgb(" .. hex .. ")"
    end
  end
  walFile:close()
end

hl.config({
  xwayland = {
    force_zero_scaling = true,
  },

  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    resize_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
    col = {
      active_border = { colors = { wal.color6 or "rgb(33ccff)", wal.color4 or "rgb(00ff99)" }, angle = 45 },
      inactive_border = wal.color3 or "rgb(595959)",
    },
  },

  decoration = {
    rounding = 5,
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    blur = {
      enabled = true,
      size = 3,
      passes = 1,
      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },

  dwindle = {
    preserve_split = true,
  },

  master = {
    new_status = "master",
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
  },

  input = {
    kb_layout = "gbx",
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = {
      natural_scroll = true,
    },
  },
})

-- Animations
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default", style = "fade" })

-- Per-device settings
hl.device({ name = "tpps/2-elan-trackpoint", natural_scroll = true })
hl.device({ name = "pebble-m350s-mouse", natural_scroll = true })

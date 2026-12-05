local function rule(match, effects)
  effects.match = match
  hl.window_rule(effects)
end

rule({ class = "^(Brave-browser)$" }, { tile = true })
rule({ class = "^(Chromium)$" }, { tile = true })
rule({ class = "^(org.pulseaudio.pavucontrol)$" }, { float = true })
rule({ class = "^(.blueman-manager-wrapped)$" }, { float = true })
rule({ class = "^(nm-connection-editor)$" }, { float = true })
rule({ class = "^(org.gnome.Calculator)$" }, { float = true })
rule({ class = "^(qalculate-gtk)$" }, { float = true })
rule({ class = "^(xdg-desktop-portal-gtk)$" }, { float = true })
rule({ title = "^(Picture-in-Picture)$" }, { float = true, pin = true, move = "69.5% 4%" })
rule({ class = ".*" }, { suppress_event = "maximize" })
rule(
  { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  { no_focus = true }
)
rule({ class = "^(jetbrains-idea)$", title = "^(win.*)$" }, { no_initial_focus = true })

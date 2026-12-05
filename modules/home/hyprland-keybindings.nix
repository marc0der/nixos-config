# Hyprland Keybindings Module
#
# All Hyprland keybindings: launchers, window management, focus/move, workspace
# switching, screenshot, audio/brightness, mouse binds, and the resize submap.
#
# Options:
#   local.hyprland-keybindings.enable - Enable Hyprland keybindings (default: false)
#
# Example usage:
#   local.hyprland-keybindings.enable = true;

{
  config,
  lib,
  ...
}:

with lib;

{
  options.local.hyprland-keybindings = {
    enable = mkEnableOption "Hyprland keybindings";
  };

  config = mkIf config.local.hyprland-keybindings.enable {
    wayland.windowManager.hyprland.extraLuaFiles.hyprland-keybindings = ./hyprland/keybindings.lua;
  };
}

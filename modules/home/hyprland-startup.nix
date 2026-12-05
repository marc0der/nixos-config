# Hyprland Startup Programs Module
#
# Programs launched once when Hyprland starts: Waybar, 1Password,
# Vorta, pywal colour application, and cliphist clipboard watchers.
#
# Options:
#   local.hyprland-startup.enable - Enable Hyprland startup programs (default: false)
#
# Example usage:
#   local.hyprland-startup.enable = true;

{
  config,
  lib,
  ...
}:

with lib;

{
  options.local.hyprland-startup = {
    enable = mkEnableOption "Hyprland startup programs";
  };

  config = mkIf config.local.hyprland-startup.enable {
    wayland.windowManager.hyprland.extraLuaFiles.hyprland-startup = ./hyprland/startup.lua;
  };
}

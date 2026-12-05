# Hyprland Window Rules Module
#
# Provides window-specific rules for Hyprland including floating, tiling,
# positioning, and behavior rules for various applications.
#
# Options:
#   local.hyprland-rules.enable - Enable Hyprland window rules
#
# Example usage:
#   local.hyprland-rules.enable = true;

{
  config,
  lib,
  ...
}:

with lib;

{
  options.local.hyprland-rules = {
    enable = mkEnableOption "Hyprland window rules";
  };

  config = mkIf config.local.hyprland-rules.enable {
    wayland.windowManager.hyprland.extraLuaFiles.hyprland-rules = ./hyprland/rules.lua;
  };
}

# Hyprland Window Manager Configuration Module
#
# Core Hyprland compositor settings: monitors, general/decoration/animation
# rules, layouts, input/device tweaks, pywal border colours and the
# qt5ct/qt6ct configs. Keybindings live in `hyprland-keybindings.nix`,
# autostarted programs in `hyprland-startup.nix`, and idle/lock/wallpaper
# services in `hyprland-extras.nix`.
#
# Options:
#   local.hyprland-config.enable - Enable Hyprland configuration
#
# Example usage:
#   local.hyprland-config.enable = true;

{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

{
  options.local.hyprland-config = {
    enable = mkEnableOption "Hyprland window manager configuration";
  };

  config = mkIf config.local.hyprland-config.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      # Session targets started by Hyprland itself
      systemd.enable = false;
      extraLuaFiles.hyprland-config = pkgs.replaceVars ./hyprland/config.lua {
        gtkTheme = config.gtk.theme.name;
      };
    };

    # Qt theming read via QT_QPA_PLATFORMTHEME
    home.file = {
      ".config/qt5ct/qt5ct.conf".source = ../../qt/qt5ct.conf;
      ".config/qt6ct/qt6ct.conf".source = ../../qt/qt6ct.conf;
    };
  };
}

# Music Production Profile
#
# This profile module provides music production and audio/video tools
# used for music creation, recording, editing, and transcription.
#
# Options:
#   local.profiles.music-production.enable - Enable music production packages and tools
#
# Example usage:
#   local.profiles.music-production.enable = true;

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.local.profiles.music-production;

  # Ardour with pipewire's JACK libraries
  ardourPwJack = pkgs.symlinkJoin {
    name = "ardour-pw-jack";
    paths = [ pkgs.ardour ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/*; do
        wrapProgram "$bin" --prefix LD_LIBRARY_PATH : ${pkgs.pipewire.jack}/lib
      done
    '';
  };
in
{
  options.local.profiles.music-production = {
    enable = lib.mkEnableOption "music production profile";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      ardourPwJack
      musescore
      transcribe
      ffmpeg
      yt-dlp
    ];

    xdg.desktopEntries = {
      moises = {
        name = "Moises";
        comment = "Music Studio";
        exec = "brave --enable-features=UseOzonePlatform --ozone-platform=wayland --app=\"https://studio.moises.ai/library\"";
        icon = "Moises";
        terminal = false;
        type = "Application";
        categories = [
          "AudioVideo"
          "Music"
        ];
      };
    };
  };
}

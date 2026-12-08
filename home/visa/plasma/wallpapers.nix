{ config, pkgs, ... }:
let
  # cycle through the wallpapers in ~/Pictures/Wallpapers
  rotateWallpaper = pkgs.writeShellScript "plasma-wallpaper-rotate" ''
    set -euo pipefail
    dir="$HOME/Pictures/Wallpapers"
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/plasma-wallpaper-rotate.index"

    shopt -s nullglob
    files=("$dir"/*.jpg "$dir"/*.jpeg "$dir"/*.png "$dir"/*.webp)

    wallpapers=()
    for f in "''${files[@]}"; do
      case "$f" in
        */fastfetch-logo.jpg) continue ;;
      esac
      wallpapers+=("$f")
    done

    [ "''${#wallpapers[@]}" -gt 0 ] || exit 0

    idx=0
    if [ -f "$state" ]; then
      idx=$(<"$state")
    fi
    idx=$(( (idx + 1) % ''${#wallpapers[@]} ))
    printf '%s\n' "$idx" > "$state"

    exec ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-wallpaperimage "''${wallpapers[$idx]}"
  '';
in
{
  # wallpapers (managed files)
  home.file."Pictures/Wallpapers/ergo-proxy-kw9yj7-1920x1080.png".source =
    ../../../assets/wallpapers/ergo-proxy-kw9yj7-1920x1080.png;
  home.file."Pictures/Wallpapers/715139.jpg".source = ../../../assets/wallpapers/715139.jpg;
  home.file."Pictures/Wallpapers/lain-suburban-cool-blue-wallhaven-xelyx3.jpg".source =
    ../../../assets/wallpapers/lain-suburban-cool-blue-wallhaven-xelyx3.jpg;
  home.file."Pictures/Wallpapers/overcast-suburban-powerlines-wallhaven-d889yo.jpg".source =
    ../../../assets/wallpapers/overcast-suburban-powerlines-wallhaven-d889yo.jpg;
  home.file."Pictures/Wallpapers/ergo-proxy-ne782l-2500x1406.jpg".source =
    ../../../assets/wallpapers/ergo-proxy-ne782l-2500x1406.jpg;
  home.file."Pictures/Wallpapers/HX9lDRKacAAYOY1.jpg".source =
    ../../../assets/wallpapers/HX9lDRKacAAYOY1.jpg;
  home.file."Pictures/Wallpapers/termina-2-slytherin-anime.jpg".source =
    ../../../assets/wallpapers/termina-2-slytherin-anime.jpg;
  home.file."Videos/Live Wallpapers/default.mp4".source = ../../../assets/live-wallpapers/default.mp4;

  # wallpaper rotation (every two hours)
  home.file.".local/bin/plasma-wallpaper-rotate".source = rotateWallpaper;

  systemd.user.services.plasma-wallpaper-rotate = {
    Unit.Description = "Rotate the Plasma desktop wallpaper";
    Service = {
      Type = "oneshot";
      ExecStart = "${rotateWallpaper}";
    };
  };

  systemd.user.timers.plasma-wallpaper-rotate = {
    Unit.Description = "Rotate the Plasma desktop wallpaper every two hours";
    Timer = {
      OnBootSec = "5min";
      OnUnitActiveSec = "2h";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # Telegram Desktop theme generated to match current KDE Plasma colors (apply in Telegram settings)
  xdg.dataFile."TelegramDesktop/tdata/themes/TokyoNightStormPlasma.tdesktop-theme".source =
    ../../../assets/telegram/TokyoNightStormPlasma.tdesktop-theme;

}

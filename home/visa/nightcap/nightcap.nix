{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.nightcap ];

  # nightcap
  home.activation.nightcapConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        dir="$HOME/.config/mocktail"
        $DRY_RUN_CMD mkdir -p "$dir"
        if [ ! -f "$dir/fflags.json" ]; then
          $DRY_RUN_CMD cat > "$dir/fflags.json" << 'JSON'
    {
      "FFlagDebugDisplayFPS": true,
      "DFFlagReduceCPUWhenBG": true,
      "FIntRobloxGuiBlurIntensity": 0,
      "DFFlagEnableMeshPreloading": true,
      "DFFlagEnableTexturePreloading": true,
      "DFFlagEnableSoundPreloading": true
    }
    JSON
        fi
        if [ ! -f "$dir/config.yaml" ]; then
          $DRY_RUN_CMD cat > "$dir/config.yaml" << 'YAML'
    graphics:
      frame_rate_limit: display
      vsync: off
    input:
      raw_mouse: true
      system_cursor: true
    overlay:
      ping: true
      position: top_right
    YAML
        fi
  '';
}

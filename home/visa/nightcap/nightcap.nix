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
      "DFFlagReduceCPUWhenBG": true,
      "FIntFRMMaxGrassDistance": 0,
      "FIntFRMMinGrassDistance": 0,
      "FIntRobloxGuiBlurIntensity": 0
    }
    JSON
        fi
        if [ ! -f "$dir/config.yaml" ]; then
          $DRY_RUN_CMD cat > "$dir/config.yaml" << 'YAML'
    graphics:
      frame_rate_limit: display
      vsync: off
    YAML
        fi
  '';
}

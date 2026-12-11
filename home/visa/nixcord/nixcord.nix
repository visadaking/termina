{
  config,
  lib,
  pkgs,
  ...
}:
let
  vencordBase = builtins.fromJSON (builtins.readFile ./vesktop/settings/settings.json);
  vencordSettings = vencordBase // {
    plugins = vencordBase.plugins // {
      webScreenShareFixes = {
        enabled = true;
      };
      Questcord = {
        enabled = true;
      };
    };
  };
  vencordSettingsFile = pkgs.writeText "vesktop-vencord-settings.json" (
    builtins.toJSON vencordSettings
  );
  vesktopSettingsDir = "${config.programs.nixcord.vesktop.configDir}/settings";
in
{
  programs.nixcord = {
    enable = true;
    discord.enable = false;

    # Vencord userplugins (bundled into the Vencord build)
    userPlugins = {
      questcord = "github:zpt0/Questcord/5598f677ada513ba930ac59e3e53caf27efed90d";
    };

    vesktop = {
      enable = true;
      autoscroll.enable = true;
      settings = builtins.fromJSON (builtins.readFile ./vesktop/settings.json);
    };

    # Preserve existing Vencord settings/plugins exactly, plus screen share fixes
    extraConfig = vencordSettings;
  };

  # nixcord links Vencord settings into the store, which makes them read-only
  # and stops Vesktop from saving changes. Keep a writable copy instead.
  home.file."${vesktopSettingsDir}/settings.json".enable = false;
  home.activation.vesktopVencordSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    target="${vesktopSettingsDir}/settings.json"
    if [ ! -e "$target" ] || [ -L "$target" ]; then
      $DRY_RUN_CMD ${pkgs.coreutils}/bin/rm -f "$target"
      $DRY_RUN_CMD ${pkgs.coreutils}/bin/install -D -m 644 ${vencordSettingsFile} "$target"
    fi
  '';

  # Keep custom desktop entry (middle-click autoscroll + icon)
  xdg.desktopEntries.vesktop = {
    name = "Vesktop";
    genericName = "Internet Messenger";
    comment = "Alternative Discord client with Vencord built-in";
    exec = "vesktop --enable-blink-features=MiddleClickAutoscroll %U";
    icon = "vesktop";
    terminal = false;
    type = "Application";
    categories = [
      "Network"
      "InstantMessaging"
      "Chat"
    ];
    mimeType = [ "x-scheme-handler/discord" ];
    settings = {
      Keywords = "discord;vencord;electron;chat";
      StartupWMClass = "Vesktop";
      Version = "1.5";
    };
  };
}

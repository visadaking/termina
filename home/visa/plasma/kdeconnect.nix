{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Adds reboot/poweroff (systemctl, polkit/session-dependent), Sunshine controls, sunshine-screen dim/restore.
  # NOTE: kdeconnectd reads this file with QSettings (INI format), so the JSON must be
  # written as an INI-quoted string with escaped inner quotes - a raw unquoted JSON
  # value gets comma-split by QSettings and the phone receives an empty command list.
  kdeconnectCommands = {
    "8a05428f_5569_471f_8e19_0f3f18f7743c" = {
      name = "Lock Screen";
      command = "loginctl lock-session";
    };
    "c0c0d80a_8139_4c3d_8834_6efb34cfa197" = {
      name = "Unlock Screen";
      command = "loginctl unlock-session";
    };
    "d6c72055_a741_4584_8207_1a8933b95986" = {
      name = "Restart";
      command = "systemctl reboot";
    };
    "032d737c_5b31_470a_a024_49d00a50162b" = {
      name = "Power Off";
      command = "systemctl poweroff";
    };
    "a8d40325_b018_49ca_a0c3_a7c7cedf0dbd" = {
      name = "Sunshine Start";
      command = "systemctl --user start sunshine";
    };
    "643440b3_4fc8_4fd6_84d9_804a6b30503d" = {
      name = "Sunshine Restart";
      command = "systemctl --user restart sunshine";
    };
    "6ac9a6ba_878a_4e38_8acd_0cfa67c76cf0" = {
      name = "Sunshine Stop";
      command = "systemctl --user stop sunshine";
    };
    "b1f0d2a4_3c6e_4f8a_9b1d_2e4f6a8c0d1e" = {
      name = "Screen Off";
      command = "sunshine-screen off";
    };
    "e2a1b3c4_5d6f_4789_8a0b_1c2d3e4f5a6b" = {
      name = "Screen On";
      command = "sunshine-screen on";
    };
    "3f5e2a1b_7c4d_4e8f_9a0b_1c2d3e4f5a61" = {
      name = "Sleep";
      command = "systemctl suspend";
    };
    "5c7d9e1f_2a3b_4c5d_8e9f_0a1b2c3d4e52" = {
      name = "Bluetooth On";
      command = "bluetooth-toggle.sh on";
    };
    "7e9f1a2b_4c5d_4e6f_8a0b_2c3d4e5f6a73" = {
      name = "Bluetooth Off";
      command = "bluetooth-toggle.sh off";
    };
    "9a1b2c3d_5e4f_4a6b_8c7d_3e4f5a6b7c84" = {
      name = "Bluetooth Release";
      command = "bluetooth-toggle.sh release";
    };
    "b2c3d4e5_6f7a_4b8c_9d0e_4f5a6b7c8d95" = {
      name = "Bluetooth Toggle";
      command = "bluetooth-toggle.sh toggle";
    };
    "c4d5e6f7_8a9b_4c0d_1e2f_3a4b5c6d7ea6" = {
      name = "Update";
      command = "kitty bash -c 'nix flake update --flake /home/visa/Projects/nix/termina; echo; echo \"update done - press Enter to close\"; read x'";
    };
    "d6e7f8a9_b0c1_4d2e_3f4a_5b6c7d8e9fb7" = {
      name = "Switch";
      command = "kitty bash -c 'sudo -n /run/current-system/sw/bin/nixos-rebuild switch --flake /home/visa/Projects/nix/termina; echo; echo \"switch done - press Enter to close\"; read x'";
    };
  };
  # Escape for the INI-quoted value. kdeconnectd reads this file with QSettings
  # (IniFormat), which UNESCAPES the raw value when reading - so the JSON's own
  # escapes must survive that pass: '\' -> '\\' and '"' -> '\"'.
  # Quote-only escaping is not enough once a command contains quotes (e.g. the
  # kitty popups): toJSON's \" would become \" in the file, QSettings reads a
  # bare quote, the value gets truncated mid-string and the phone receives
  # invalid JSON => empty command list.
  kdeconnectCommandsIni = lib.replaceStrings [ "\\" "\"" ] [ "\\\\" "\\\"" ] (
    builtins.toJSON kdeconnectCommands
  );

  # kdeconnectd is a QApplication and Qt treats an unreachable platform plugin
  # as fatal (qFatal -> SIGABRT), see https://bugs.kde.org/show_bug.cgi?id=529940.
  # Plasma D-Bus-activates org.kde.kdeconnect during early session startup, which
  # can easily happen before plasma-kwin_wayland has created its socket; the
  # daemon then aborts and drkonqi pops a coredump dialog at login.
  # Wait (max 5s) for the compositor socket before exec'ing, and only fall back
  # to a headless platform when none shows up, so the daemon never aborts.
  # Waiting keeps the normal Wayland platform, which the clipboard plugin needs
  # for wlr-data-control (KSystemClipboard).
  kdeconnectd = pkgs.writeShellScript "kdeconnectd-wait" ''
    daemon=${lib.getExe' pkgs.kdePackages.kdeconnect-kde "kdeconnectd"}

    if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
      found=
      i=0
      while [ "$i" -lt 50 ]; do
        wl="$WAYLAND_DISPLAY"
        if [ -z "$wl" ]; then
          for s in "$XDG_RUNTIME_DIR"/wayland-*; do
            [ -S "$s" ] && wl="''${s##*/}"
          done
        fi
        if [ -n "$wl" ] && [ -S "$XDG_RUNTIME_DIR/$wl" ]; then
          export WAYLAND_DISPLAY="$wl"
          found=1
          break
        fi
        i=$((i + 1))
        sleep 0.1
      done
      [ -n "$found" ] || export QT_QPA_PLATFORM=offscreen
    fi

    exec "$daemon" "$@"
  '';
in
{
  # Use the waiting wrapper for D-Bus activation instead of the plain binary.
  # XDG_DATA_HOME (~/.local/share) is searched before the system profile, so
  # this takes precedence over the service file shipped in the nixpkgs package.
  home.file.".local/share/dbus-1/services/org.kde.kdeconnect.service".text = ''
    [D-BUS Service]
    Name=org.kde.kdeconnect
    Exec=${kdeconnectd}
  '';

  home.activation.kdeconnectRuncommand = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    kde_dir="$HOME/.config/kdeconnect/5356cbe09e0a454cbcf086511c34833e/kdeconnect_runcommand"
    $DRY_RUN_CMD mkdir -p "$kde_dir"
    $DRY_RUN_CMD install -m 600 ${pkgs.writeText "kdeconnect-runcommand-config" ''
      [General]
      commands="${kdeconnectCommandsIni}"
    ''} "$kde_dir/config"
  '';
}

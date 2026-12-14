{ lib, pkgs, ... }:
let
  waitForNetwork = pkgs.writeShellScript "wait-for-network" ''
    set -eu
    host="''${1:?usage: wait-for-network <host> [timeout-seconds]}"
    timeout="''${2:-30}"
    deadline=$((SECONDS + timeout))
    while ! ${pkgs.glibc.getent}/bin/getent ahosts "$host" >/dev/null 2>&1; do
      if [ "$SECONDS" -ge "$deadline" ]; then
        echo "wait-for-network: could not resolve $host after ''${timeout}s" >&2
        exit 1
      fi
      sleep 1
    done
  '';
in
{
  # WirePlumber keeps a stale BlueZ SPA handle across S3 resume; restart it
  # after systemd-sleep thaws the user slice.
  powerManagement.resumeCommands = ''
    ${pkgs.util-linux}/bin/runuser -u visa -- \
      ${pkgs.coreutils}/bin/env XDG_RUNTIME_DIR=/run/user/$(${pkgs.coreutils}/bin/id -u visa) \
      ${pkgs.systemd}/bin/systemctl --user try-restart wireplumber.service || true
  '';

  # These timers run immediately after resume; wait for DNS before trying.
  systemd.services.flatpak-managed-install-timer.serviceConfig.ExecStartPre = [
    "${waitForNetwork} dl.flathub.org 30"
  ];
  systemd.services.fwupd-refresh.serviceConfig.ExecStartPre = [
    "${waitForNetwork} cdn.fwupd.org 30"
  ];

  # memory pressure handling
  systemd.oomd = {
    enable = true;
    enableUserSlices = true;
    enableSystemSlice = true;
  };

  # limit persistent journal size
  services.journald.settings.Journal = {
    SystemMaxUse = "1G";
    MaxRetentionSec = "1month";
  };

  # power profiles for Plasma
  services.power-profiles-daemon.enable = true;

  # removable disk management
  services.udisks2.enable = true;

  # SSH server - disabled by default, re-enable when needed
  # services.openssh.enable = true when needed
  services.openssh.enable = false;

  # tailscale without autostart
  services.tailscale.enable = true;
  systemd.services.tailscaled.wantedBy = lib.mkForce [ ];

  # netbird without autostart
  services.netbird.enable = true;
  systemd.services.netbird.wantedBy = lib.mkForce [ ];

  # speech-dispatcher is the 2nd worst feature to exist (it crashes discord)
  systemd.user.services.speech-dispatcher.enable = false;
  systemd.user.sockets.speech-dispatcher.enable = false;

  # avoid ksshaskpass GUI prompts/errors in terminal git/ssh flows
  programs.ssh.enableAskPassword = false;
}

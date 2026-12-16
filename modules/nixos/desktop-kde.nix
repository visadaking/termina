{ config, lib, pkgs, ... }:
let
  plasmaWorkspace = pkgs.kdePackages.plasma-workspace;

  # nixpkgs propagates the experimental Union Qt style through
  # plasma-workspace, putting its ABI-broken plugin into QT_PLUGIN_PATH.
  # Filter it out before Plasma starts so every session app inherits a
  # clean environment without rebuilding the whole KDE stack.
  plasmaSessionWrapper = pkgs.writeShellScript "plasma-session-no-union" ''
    set -e
    strip_union() {
      local IFS=:
      local part out=""
      for part in $1; do
        case "$part" in
          *-union-*) continue ;;
        esac
        out="''${out:+$out:}$part"
      done
      printf '%s' "$out"
    }
    QT_PLUGIN_PATH="$(strip_union "''${QT_PLUGIN_PATH:-}")"
    QML2_IMPORT_PATH="$(strip_union "''${QML2_IMPORT_PATH:-}")"
    NIXPKGS_QT6_QML_IMPORT_PATH="$(strip_union "''${NIXPKGS_QT6_QML_IMPORT_PATH:-}")"
    export QT_PLUGIN_PATH QML2_IMPORT_PATH NIXPKGS_QT6_QML_IMPORT_PATH
    exec ${plasmaWorkspace}/libexec/plasma-dbus-run-session-if-needed \
      ${plasmaWorkspace}/bin/.startplasma-wayland-wrapped "$@"
  '';

  plasmaSession = pkgs.runCommand "plasma-session-no-union" { } ''
    mkdir -p $out/share/wayland-sessions
    cp -a ${plasmaWorkspace.sessions}/share/wayland-sessions/. $out/share/wayland-sessions/
    chmod -R u+w $out/share/wayland-sessions
    sed -i 's|^Exec=.*|Exec=${plasmaSessionWrapper}|' $out/share/wayland-sessions/plasma.desktop
    sed -i 's|^TryExec=.*|TryExec=${plasmaSessionWrapper}|' $out/share/wayland-sessions/plasma.desktop
  '' // { providedSessions = [ "plasma" ]; };
in
{
  services.xserver.enable = true; # wish that steam was native wayland so i can nuke xserver off my pc and this planet :)
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.sessionPackages = lib.mkForce [ plasmaSession ];

  # kscreenlocker probes the kde-fingerprint PAM service even when fprintd is
  # disabled. NixOS only ships it when services.fprintd.enable is on, so it
  # otherwise falls back to /etc/pam.d/other and spams pam_warn on every
  # unlock attempt. Deny fingerprint auth cleanly when no reader is configured.
  security.pam.services.kde-fingerprint = lib.mkIf (!config.services.fprintd.enable) {
    text = ''
      auth required ${pkgs.linux-pam}/lib/security/pam_deny.so
      account required ${pkgs.linux-pam}/lib/security/pam_deny.so
      password required ${pkgs.linux-pam}/lib/security/pam_deny.so
      session required ${pkgs.linux-pam}/lib/security/pam_deny.so
    '';
  };

  # xwayland (the better x11)
  programs.xwayland.enable = true;

  # kde slop
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    akonadiconsole
    akonadi-import-wizard
    ark
    elisa
    kmail
    kontact
    merkuro
    okular
    qrca
    # experimental Plasma theme; its Qt plugin is built against a different
    # Qt private ABI than other apps and breaks platform-theme loading
    union
  ];

  # ewterm ugly terminal
  services.xserver.excludePackages = [ pkgs.xterm ];

  # kde connect
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.kate
    kdePackages.kzones
    kdePackages.dynamic-workspaces
    kdePackages.discover
    kdePackages.partitionmanager
  ];
}

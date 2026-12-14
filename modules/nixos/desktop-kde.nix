{ config, lib, pkgs, ... }:
{
  services.xserver.enable = true; # wish that steam was native wayland so i can nuke xserver off my pc and this planet :)
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;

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

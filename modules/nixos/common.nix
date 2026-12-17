{
  pkgs,
  lib,
  ...
}:
{
  # Shared system defaults (reusable across hosts). Host-specific hardware/quirks
  # belong in hosts/<name>/default.nix or hardware.nix.

  # UEFI
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.timeout = 1;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  systemd.settings.Manager.DefaultTimeoutStopSec = "20s";
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "20s";

  time.timeZone = "Asia/Jerusalem";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocales = [ "en_IL/UTF-8" ];
  services.xserver.xkb = {
    layout = "us,il";
    variant = ",";
    options = "grp:alt_shift_toggle";
  };

  # networking
  networking.networkmanager.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  # prevent stale/broken initrd NM units from being linked on normal boots
  systemd.services.NetworkManager-initrd.enable = false;
  systemd.services.NetworkManager-config-initrd.enable = false;
  systemd.services.NetworkManager-wait-online-initrd.enable = false;

  # pipewire
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    extraConfig.pipewire."92-hifi-audio" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.allowed-rates" = [
          44100
          48000
          88200
          96000
          176400
          192000
        ];
        "default.clock.quantum" = 1024;
        "default.clock.min-quantum" = 32;
        "default.clock.max-quantum" = 2048;
      };
    };
  };
  security.rtkit.enable = true;

  # screen sharing / portals (Wayland)
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    config.common.default = "kde";
  };

  # bluetooth for TP-LINK UB600 / RTL8761BU
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  # BLE MIDI is unused; its GATT profile Release call is denied by the
  # D-Bus policy on every session logout ("A security policy denied").
  hardware.bluetooth.disabledPlugins = [ "midi" ];
  hardware.bluetooth.settings = {
    General = {
      ControllerMode = "dual";
      FastConnectable = false;
      Privacy = "device";
    };
    Policy = {
      AutoEnable = true;
      # The buds keep advertising HID/audio SDP records while asleep in
      # the case. The stock 7 attempts x 64s produced the "Host is down"
      # storm in the journal; Maid BT owns reconnect scheduling, so keep
      # only a short ladder for the link-loss case.
      ReconnectAttempts = 3;
      ReconnectIntervals = "5,20,60";
    };
  };

  # QMK keyboards
  hardware.keyboard.qmk.enable = true;

  # appimage support
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # AMD
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libva
      libvdpau-va-gl
    ];
  };

  # zram swap
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  # zram is cheap
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.watermark_scale_factor" = 125;
  };

  # periodic TRIM for SSD/NVMe
  services.fstrim.enable = true;

  # flatpak
  services.flatpak.enable = true;
  services.flatpak.packages = [
    "org.desktop_plus.desktop-plus"
    "com.nuclearplayer.Nuclear"
  ];
  services.flatpak.update.auto = {
    enable = true;
    onCalendar = "weekly";
  };

  users.users.visa = {
    isNormalUser = true;
    description = "visa";
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
      "video"
      "audio"
      "i2c"
    ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;

  # unfree software
  nixpkgs.config.allowUnfree = true;

  # firmware updates (do not turn this off)
  hardware.enableRedistributableFirmware = true;

  # fwupd/LVFS firmware updates
  services.fwupd.enable = true;

  # localsend
  programs.localsend.enable = true;

  # ladybird browser
  programs.ladybird.enable = true;

  # fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
    corefonts
    font-awesome
    nerd-fonts.symbols-only
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    maple-mono.NF
  ];
  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      serif = [
        "Noto Serif"
        "DejaVu Serif"
      ];
      sansSerif = [
        "Noto Sans"
        "DejaVu Sans"
      ];
      monospace = [
        "JetBrainsMono Nerd Font"
        "FiraCode Nerd Font"
        "DejaVu Sans Mono"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

}

{ pkgs, ... }:
let
  # makemkv 2.0.0 pinned: upstream serves the 2.1.0 tarballs under the normal
  # download names, /old/ still has the real 2.0.0.
  makemkv = pkgs.makemkv.overrideAttrs (_: {
    version = "2.0.0";
    srcs = [
      (pkgs.fetchurl {
        url = "https://www.makemkv.com/download/old/makemkv-bin-2.0.0.tar.gz";
        hash = "sha256-8SZedIdaGG79+7vsdFmmTpaQM1FeU8vE2AXwo3TwoSQ=";
      })
      (pkgs.fetchurl {
        url = "https://www.makemkv.com/download/old/makemkv-oss-2.0.0.tar.gz";
        hash = "sha256-Q1MWstIZ60jIgFJlV63dB2tfXm3lFxQkx2UfnKyVsWE=";
      })
    ];
  });
in
{
  # core utils
  environment.systemPackages = with pkgs; [
    # core
    gcc
    gnumake
    binutils
    pkg-config
    psmisc
    xdg-utils
    procps
    wget
    curl
    git
    python3
    ffmpeg-full
    ffmpegthumbnailer
    zip
    unzip
    ripgrep
    fd
    nil
    playerctl
    jq
    nodejs
    libnotify

    # system/tools
    vim
    neovim
    nano
    pciutils
    usbutils
    fastfetch
    ethtool
    alsa-utils
    pulseaudio # provides pactl/pacmd for PipeWire pulse compat
    imagemagick
    lm_sensors
    openssl
    openssh
    ddrescue
    qdiskinfo
    qdirstat
    smartmontools
    sbctl
    ntfs3g
    exfatprogs # NTFS/exFAT support
    netbird

    # media / streaming (service/app)
    sunshine
    makemkv # dvd/blu-ray -> mkv ripping (gui + makemkvcon)
  ];

  # filesystems
  boot.supportedFilesystems = [
    "ntfs"
    "exfat"
  ];
}

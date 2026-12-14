{ pkgs, ... }:

let
  # native OpenAL Soft (Windows DLLs) for wine prefixes; see pkgs/openal-win.nix
  openal-win = pkgs.callPackage ../../pkgs/openal-win.nix { };
  epic-games-launcher = pkgs.callPackage ../../pkgs/epic-games-launcher.nix { };
in
{
  # gaming (optional/labeled). /games is mounted in hardware.nix and NEVER touched.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = false;
    dedicatedServer.openFirewall = false;
    # declarative compatibility
    # ProtonPlus is no longer used; compatibility tools are declarative.
    extraCompatPackages = with pkgs; [
      proton-ge-bin
      proton-cachyos-bin
    ];
  };

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };
  programs.gamemode.enable = true;

  # allow gamemode's cpugovctl to change CPU governor without this stupid popup
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.policykit.exec" &&
          subject.isInGroup("wheel")) {
        var prog = action.lookup("program");
        if (prog.indexOf("cpugovctl") > -1 || prog.indexOf("gamemode") > -1) {
          return polkit.Result.YES;
        }
      }
    });
  '';

  # mesa shader cache size (not VRAM-reserved)
  environment.sessionVariables = {
    MESA_SHADER_CACHE_MAX_SIZE = "12G";
  };

  # increase vm.max_map_count for Proton/Wine/game compatibility
  boot.kernel.sysctl = {
    "vm.max_map_count" = 1048576;
  };

  # no, i do not want my dualsense controller as a mousepad.
  services.udev.extraRules = ''
    # usb
    ATTRS{name}=="Sony Interactive Entertainment Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    ATTRS{name}=="Sony Interactive Entertainment DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    # bluetooth
    ATTRS{name}=="Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
    ATTRS{name}=="DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"

    # Keychron C3 Pro 8K exposes extra HID interfaces misdetected as joysticks
    KERNEL=="event*", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="0530", ENV{ID_INPUT_JOYSTICK}=="1", ENV{ID_INPUT_JOYSTICK}="", TAG-="joystick"
  '';

  # udev rules for Steam-supported controllers/VR devices (improved device access in Steam)
  hardware.steam-hardware.enable = true;

  # libratbag daemon for gaming mouse configuration (Piper GUI optional/not installed)
  services.ratbagd.enable = true;

  # kernel support
  boot.kernelModules = [ "ntsync" ];

  environment.systemPackages = with pkgs; [
    epic-games-launcher
    heroic-unwrapped
    # heroic-unwrapped runs without the FHS runtime that the wrapped
    # package bundles; keep the helper tools winetricks/installers expect.
    cabextract
    p7zip
    faugus-launcher
    mangohud
    gamescope
    # wine staging 64bit
    unstable.wineWow64Packages.staging
    winetricks
    # windows vst bridge for audio plugins (includes its own wine)
    yabridge
    openal-win
    # common gaming/audio libs
    openal
    SDL2
    alsa-lib
    libpulseaudio
  ];
}

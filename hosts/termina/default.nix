{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.users.users.visa.home;
  repo = "${home}/Projects/nix/termina";
  hostFile = "${repo}/hosts/termina/default.nix";
in
{
  # Host-specific config for "termina" (hardware quirks, peripherals, host toggles).
  # Shared/reusable defaults live in modules/nixos/*.
  imports = [
    ./hardware.nix
    ../../modules/nixos
  ];

  networking.hostName = "termina";
  # future laptop configuration here

  # termina hardware stuff
  termina.vm.enable = false;
  boot.blacklistedKernelModules = [
    "sp5100_tco"
  ]
  ++ lib.optionals (!config.termina.vm.enable) [
    "kvm"
    "kvm_amd"
  ];

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "vm-on" ''
      set -euo pipefail
      file="${hostFile}"
      if grep -Eq '^[[:space:]]*termina\.vm\.enable = true;' "$file"; then
        echo "VM/KVM already enabled in config. Rebuilding to ensure state..."
      else
        sed -i -E 's/^([[:space:]]*)termina\.vm\.enable = false;/\1termina.vm.enable = true;/' "$file"
        echo "Enabled termina.vm.enable in $file"
      fi
      sudo nixos-rebuild switch --flake ${repo}#termina
      echo "VM/KVM enabled. You may need to log out/in for group access and reboot if KVM modules were previously blacklisted/unloaded."
    '')
    (pkgs.writeShellScriptBin "vm-off" ''
      set -euo pipefail
      file="${hostFile}"
      if grep -Eq '^[[:space:]]*termina\.vm\.enable = false;' "$file"; then
        echo "VM/KVM already disabled in config. Rebuilding to ensure state..."
      else
        sed -i -E 's/^([[:space:]]*)termina\.vm\.enable = true;/\1termina.vm.enable = false;/' "$file"
        echo "Disabled termina.vm.enable in $file"
      fi
      sudo nixos-rebuild switch --flake ${repo}#termina
      echo "VM/KVM disabled. Reboot recommended to ensure KVM modules are not loaded."
    '')
    (pkgs.writeShellScriptBin "vm-status" ''
      set -euo pipefail
      file="${hostFile}"
      if grep -Eq '^[[:space:]]*termina\.vm\.enable = true;' "$file"; then
        echo "config: enabled"
      elif grep -Eq '^[[:space:]]*termina\.vm\.enable = false;' "$file"; then
        echo "config: disabled"
      else
        echo "config: unknown"
      fi
      echo "kvm modules loaded:"
      lsmod | grep '^kvm' || echo "  (none)"
      echo "groups:"
      id -nG "$USER" | tr ' ' '\n' | grep -E '^(libvirtd|kvm)$' || echo "  (not in libvirtd/kvm)"
    '')
  ];

  # wake on lan
  # sleep for wol
  # Configure the .link directly instead of networking.interfaces.eno1 so
  # NixOS does not generate per-interface proxy_arp/use_tempaddr sysctls that
  # fail before eno1 exists during early boot.
  systemd.network.links."40-eno1" = {
    matchConfig.OriginalName = "eno1";
    linkConfig.WakeOnLan = "magic";
  };

  # for cameera and cd drive
  boot.kernelModules = [
    "btusb"
    "sr_mod"
    "sg" # scsi generic, makemkv needs /dev/sg* to see the drive
    "cdrom"
    "uvcvideo"
  ];

  # i2c/DDC access (for ddcutil / sunshine-screen)
  hardware.i2c.enable = true;

  # udev rules for usb peripherals
  services.udev.extraRules = lib.mkAfter ''
    # disable autosuspend for bluetooth
    SUBSYSTEM=="usb", ATTR{bDeviceClass}=="e0", ATTR{bDeviceSubClass}=="01", ATTR{bDeviceProtocol}=="01", TEST=="power/control", ATTR{power/control}="on"

    # ASUS AURA LED controller: on-board RGB mcu, aura disabled in bios, keep it off the bus
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="0b05", ATTR{idProduct}=="19af", ATTR{authorized}="0"

    # PROM21 xHCI (0000:0c:00.0): wakeup enabled + pending USB wake makes
    # hcd_pci_suspend return -EBUSY (-16) and abort system suspend. Disable
    # wakeup on this controller so suspend can complete reliably.
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x1022", ATTR{device}=="0x43f7", TEST=="power/wakeup", ATTR{power/wakeup}="disabled"
  '';

  # smart health
  services.smartd.enable = true;

  # mDNS / local network discovery
  services.avahi.enable = false;

  # location service (not needed)
  services.geoclue2.enable = false;

  system.stateVersion = "26.11";
}

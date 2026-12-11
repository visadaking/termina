{
  config,
  lib,
  pkgs,
  ...
}:
{
  # cachyos EAC kernel as the daily driver. fortnite's easy anti-cheat
  # (linux v2) checks lockdown, signed modules, kexec and the iommu params at
  # boot, so they are always on instead of behind a specialisation.

  chaotic.cachyos-eac.enable = true;

  boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;

  # root is XFS on NVMe; both are modules in the CachyOS kernel. the base list
  # also names modules that are built-in here, which breaks the initrd shrink
  # step, so keep only real modules.
  boot.initrd.availableKernelModules = lib.mkForce [
    "nvme"
    "xfs"
    "usb_storage"
    "sr_mod"
  ];

  # the cachyos module defaults to intel_iommu=on, but EAC greps for the literal
  # string even on AMD, so keep it alongside the AMD-specific params.
  boot.kernelParams = [
    "lockdown=integrity"
    "module.sig_enforce=1"
    "iommu.passthrough=0"
    "intel_iommu=on"
    "amd_iommu=force_isolation"
    "sysctl.kernel.kexec_load_disabled=1"
  ];

  # nixos kernels ship unsigned; sign them so they still boot with Secure Boot
  # on. the cachyos eac kernel keeps its own signature and must not be
  # re-signed.
  boot.loader.systemd-boot.extraInstallCommands = ''
    esp=${config.boot.loader.efi.efiSysMountPoint}
    for entry in "$esp"/loader/entries/*.conf; do
      kernel=
      while IFS= read -r line; do
        case "$line" in
          "linux "*) kernel=''${line#linux } ;;
        esac
      done < "$entry"
      [ -n "$kernel" ] || continue
      case "$kernel" in
        *cachyos-eac*) continue ;;
      esac
      ${lib.getExe pkgs.sbctl} sign "$esp$kernel" || true
    done
  '';

  # older cachyos kernel packages keep modules in $out and ship no depmod
  # output; newer ones use a separate modules output and run depmod themselves.
  nixpkgs.overlays = [
    (final: prev: {
      linuxPackages_cachyos-eac-bin = prev.linuxPackages_cachyos-eac-bin.extend (lpself: lpsuper: {
        kernel = lpsuper.kernel.overrideAttrs (old: {
          nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.kmod ];
          postInstall = (old.postInstall or "") + ''
            if [ -d "$out/lib/modules" ]; then
              ver=$(basename "$out"/lib/modules/*)
              depmod -b "$out" -a "$ver"
            fi
          '';
        });
      });
    })
  ];

  # escape hatch: stock nixpkgs kernel without lockdown/signature enforcement,
  # for the day you need unsigned modules or kexec. boot into it with
  # `t-normal`, then reboot. the normal kernel is not EAC-capable.
  specialisation.normal.configuration = { lib, pkgs, ... }: {
    boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
    boot.kernelParams = lib.mkForce [ ];
  };
}

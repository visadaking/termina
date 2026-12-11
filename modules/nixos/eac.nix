{
  config,
  lib,
  pkgs,
  ...
}:
{
  # cachyos EAC kernel + the boot-time lockdown/signature requirements that
  # easy anti-cheat (linux v2) checks. used by fortnite.

  chaotic.cachyos-eac.enable = true;

  # NixOS kernels ship unsigned; sign them with our own db key so they still
  # boot with Secure Boot on. The eac kernel keeps the CachyOS signature and
  # must not be re-signed.
  boot.loader.systemd-boot.extraInstallCommands = ''
    esp=${config.boot.loader.efi.efiSysMountPoint}
    for entry in "$esp"/loader/entries/*.conf; do
      eac=0
      kernel=
      while IFS= read -r line; do
        case "$line" in
          title*"(eac)"*) eac=1 ;;
          "linux "*) kernel=''${line#linux } ;;
        esac
      done < "$entry"
      [ -n "$kernel" ] || continue
      if [ "$eac" = 1 ]; then continue; fi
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

  # the module defaults to intel_iommu=on, but EAC greps for the literal string
  # even on AMD, so keep it alongside the AMD-specific params.
  specialisation.eac.configuration = { lib, pkgs, ... }: {
    boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;

    # root is XFS on NVMe; both are modules in the CachyOS kernel. the base list
    # also names modules that are built-in here, which breaks the initrd shrink
    # step, so keep only real modules.
    boot.initrd.availableKernelModules = lib.mkForce [
      "nvme"
      "xfs"
      "usb_storage"
      "sr_mod"
    ];

    boot.kernelParams = lib.mkForce [
      "lockdown=integrity"
      "module.sig_enforce=1"
      "iommu.passthrough=0"
      "intel_iommu=on"
      "amd_iommu=force_isolation"
      "sysctl.kernel.kexec_load_disabled=1"
    ];
  };
}

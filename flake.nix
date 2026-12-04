{
  description = "termina";

  inputs = {
    # nixos stable
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # unstable packages on stable base
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    sunshine-screen = {
      url = "github:visadaking/sunshine-screen";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/?ref=latest";
    };

    # maidware project
    maid-bt = {
      url = "github:Maidware-Project/Maid-BT";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    maid-runner = {
      url = "github:Maidware-Project/Maid-Runner";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Universal Android Debloater Next Generation (GUI + CLI)
    uad-ng = {
      url = "github:Universal-Debloater-Alliance/universal-android-debloater-next-generation";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sable-next = {
      url = "https://git.sable.moe/SableClient/sable-next/archive/59ad24fc9a652fce8593cbda104dbaa151f0b9aa.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nightcap = {
      url = "github:CoderDayton/nightcap";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    chaotic = {
      url = "github:chaotic-cx/nyx";
    };

  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      plasma-manager,
      sunshine-screen,
      nix-flatpak,
      maid-bt,
      maid-runner,
      nixvim,
      nix-index-database,
      nixcord,
      sable-next,
      chaotic,
      ...
    }:
    let
      system = "x86_64-linux";
      mkHost =
        hostName:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs self; };
          modules = [
            ({ lib, ... }: {
              system.configurationRevision = lib.mkDefault (self.shortRev or self.dirtyShortRev or "unknown");
            })
            ./hosts/${hostName}
            chaotic.nixosModules.default
            nix-flatpak.nixosModules.nix-flatpak
            home-manager.nixosModules.home-manager
            nix-index-database.nixosModules.nix-index
            inputs.sops-nix.nixosModules.sops
            { programs.nix-index-database.comma.enable = true; }
            ({ config, lib, pkgs, ... }: {
              chaotic.cachyos-eac.enable = true;
              # NixOS kernels ship unsigned; sign them with our own db key so
              # they still boot with Secure Boot on. The eac kernel keeps the
              # CachyOS signature and must not be re-signed.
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
              nixpkgs.overlays = [
                (final: prev: {
                  linuxPackages_cachyos-eac-bin = prev.linuxPackages_cachyos-eac-bin.extend (lpself: lpsuper: {
                    kernel = lpsuper.kernel.overrideAttrs (old: {
                      src = final.fetchurl {
                        url = "https://archive.cachyos.org/archive/cachyos/linux-cachyos-eac-7.3.5-2-x86_64.pkg.tar.zst";
                        hash = "sha256-i5PoJSXsbmdX1rHY+yLGG0cJ+7YjmuqZEX6d+ZIHi/k=";
                      };
                      # the binary package ships no depmod output, which makes the
                      # initrd module closure fail to resolve any module
                      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.kmod ];
                      postInstall = (old.postInstall or "") + ''
                        ver=$(basename "$out"/lib/modules/*)
                        depmod -b "$out" -a "$ver"
                      '';
                    });
                  });
                })
              ];
              # AMD override: module defaults to intel_iommu=on, but EAC greps
              # for the literal string even on AMD, so keep it alongside the
              # AMD-specific params.
              specialisation.eac.configuration = { lib, pkgs, ... }: {
                boot.kernelPackages = lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;
                # root is XFS on NVMe; both are modules in the CachyOS kernel.
                # the base list also names modules that are built-in here, which
                # breaks the initrd shrink step, so keep only real modules.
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
                environment.systemPackages = [
                  (pkgs.callPackage ./pkgs/epic-games-launcher.nix { })
                ];
              };
            })
            {
              nixpkgs.config.android_sdk.accept_license = true;
              # NixOS base/core stays on 26.11 stable. User apps overlaid from unstable.
              nixpkgs.overlays = [
                (
                  final: prev:
                  let
                    unstable = import inputs.nixpkgs-unstable {
                      inherit system;
                      config.allowUnfree = true;
                    };
                  in
                  {
                    inherit unstable;

                    # keep selected user-facing packages on unstable
                    inherit (unstable)
                      amdgpu_top
                      android-tools
                      android-cli
                      appimage-run
                      audacity_3
                      bat
                      beets
                      bottles
                      dolphin-emu
                      dualsensectl
                      eartag
                      ente-auth
                      feishin
                      filezilla
                      fooyin
                      freac
                      gh
                      ghostty
                      goverlay
                      handbrake
                      heroic
                      hyfetch
                      jellyfin-media-player
                      keepassxc
                      krita
                      lazygit
                      llama-cpp
                      mediainfo
                      mission-center
                      moonlight-qt
                      mpv
                      mupen64plus
                      netbird
                      netbird-ui
                      nh
                      nicotine-plus
                      obs-studio
                      obs-studio-plugins
                      obsidian
                      onlyoffice-desktopeditors
                      opencode
                      peazip
                      prismlauncher
                      proton-ge-bin
                      proton-vpn
                      qbittorrent
                      quassel
                      reaper
                      ripgrep
                      rpcs3
                      scrcpy
                      shotcut
                      signal-desktop
                      simplex-chat-desktop
                      speedtest-cli
                      spotify
                      starship
                      steam-run
                      stoat-desktop
                      telegram-desktop
                      tokei
                      tokyonight-gtk-theme
                      typos
                      umu-launcher
                      unrar-free
                      vlc
                      wakeonlan
                      wrapOBS
                      yt-dlp
                      zoom-us
                      ;

                    uad-ng = inputs.uad-ng.packages.${system}.uad-ng;
                    uad-cli = inputs.uad-ng.packages.${system}.uad-cli;
                    sable = inputs.sable-next.packages.${system}.sable-desktop;
                    desktop-plus = final.callPackage ./pkgs/desktop-plus.nix { };
                    root = final.callPackage ./pkgs/root.nix { };
                    nightcap = inputs.nightcap.packages.${system}.default;
                    # build fixes for upstream hash/drift
                    osu-lazer = prev.osu-lazer-bin;
                    kdePackages = prev.kdePackages.overrideScope (
                      kfinal: kprev: {
                        akonadiconsole = prev.emptyDirectory;
                        akonadi-import-wizard = prev.emptyDirectory;
                        ark = prev.emptyDirectory;
                        elisa = prev.emptyDirectory;
                        kmail = prev.emptyDirectory;
                        kontact = prev.emptyDirectory;
                        merkuro = prev.emptyDirectory;
                        okular = prev.emptyDirectory;
                        qrca = prev.emptyDirectory;
                      }
                    );
                  }
                )
              ];
            }
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs system; };
              home-manager.backupCommand = "${
                nixpkgs.legacyPackages.${system}.bash
              }/bin/bash -c 'mv -- \"$1\" \"$1.bak-$(date +%s)\"' --";
              home-manager.sharedModules = [
                plasma-manager.homeModules.plasma-manager
                sunshine-screen.homeModules.default
                maid-bt.homeModules.default
                maid-runner.homeModules.default
                nixvim.homeModules.nixvim
                nixcord.homeModules.nixcord
              ];
              home-manager.users.visa = import ./home/visa;
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        termina = mkHost "termina";
        # add more hosts here: other = mkHost "other";
      };

      packages.${system} = {
        whyd = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/whyd.nix { };
        openal-win = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/openal-win.nix { };
        simp1e-tokyo-night-storm =
          nixpkgs.legacyPackages.${system}.callPackage ./pkgs/simp1e-tokyo-night-storm.nix
            { };
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}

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

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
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
      lanzaboote,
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
            nix-flatpak.nixosModules.nix-flatpak
            inputs.lanzaboote.nixosModules.lanzaboote
            home-manager.nixosModules.home-manager
            nix-index-database.nixosModules.nix-index
            inputs.sops-nix.nixosModules.sops
            { programs.nix-index-database.comma.enable = true; }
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

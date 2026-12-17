## ARCHIVED

i decided to stop using nix as of 18/12/2026, and i will not return to using it, reminder this is an opinionated configuration, so if you want to use it, change the setting to match your system.

# termina

## ARCHIEVED

i decided to stop using nix as of 18/12/2026, and i will not return to using it

a personal stable atomic configuration with semi-dendritic layout, flake + home manager + plasma manager

## layout 

```text
.
├── assets/
│   ├── brave/
│   ├── feishin/
│   ├── plasma/
│   ├── sable-themes/
│   ├── telegram/
│   └── wallpapers/
├── home/
│   └── visa/
│       ├── default.nix
│       ├── packages.nix
│       ├── brave/
│       ├── fastfetch/
│       ├── ghostty/
│       ├── nightcap/
│       ├── nixcord/
│       ├── nixvim/
│       ├── plasma/
│       ├── qbittorrent/
│       ├── sable/
│       ├── starship/
│       ├── zed/
│       └── zsh/
├── hosts/
│   └── termina/
│       ├── default.nix
│       └── hardware.nix
├── modules/
│   └── nixos/
│       ├── brave.nix
│       ├── common.nix
│       ├── default.nix
│       ├── desktop-kde.nix
│       ├── gaming.nix
│       ├── nix-ld.nix
│       ├── nix.nix
│       ├── packages.nix
│       ├── secrets.nix
│       ├── security.nix
│       ├── services.nix
│       └── virtualisation.nix
├── pkgs/
├── .gitignore
```

## commands

```sh
# edit
t-edit          # open termina in nvim

# build/switch
t-switch        # rebuild + switch, shows package diff
t-boot          # rebuild + set for next boot
t-normal        # boot the stock kernel specialisation (no eac/lockdown), then reboot
t-dry           # build without activating
t-check         # flake check
t-clean         # gc old generations + optimise store
t-roll          # roll back to previous generation
# t-switch-raw # plain nixos-rebuild switch, if nh misbehaves

# updates
t-update        # update flake inputs
t-update-input  # update one input, e.g. t-update-input nixpkgs
t-syu           # update, check, boot

# dots
t-dots "msg"    # commit + push termina-dots, bump lock here, switch

# git
t-status        # git status + remotes + recent commits
t-log           # recent commits
t-pull          # pull --ff-only
t-commit "msg"  # stage all + commit
t-push          # push current branch
t-backup        # push main to origin, rond, codeberg

# dns/network
t-dns-relax i   # temp dns relax for interface
t-dns-revert i  # revert dns relax
t-cc            # flush dns cache
netup           # start netbird + tailscaled
netup off       # stop netbird + tailscaled

# vm
vm-status       # vm/kvm status
vm-on           # enable vm/kvm
vm-off          # disable vm/kvm
```



# termina

a personal stable atomic configuration with semi-dendritic layout, flake + home manager + plasma manager

## layout 

```text
.
├── assets/
│   ├── brave/
│   ├── feishin/
│   ├── live-wallpapers/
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
t-switch        # rebuild + switch now
t-boot          # rebuild + set for next boot
t-dry           # dry build
t-check         # flake check
t-test          # check + dry build

# updates
t-update        # update flake inputs
t-update-input  # update one input, e.g. t-update-input nixpkgs
t-ch            # update nix channels
t-syu           # update, check, dry build, boot

# vm
vm-status       # vm/kvm status
vm-on           # enable vm/kvm
vm-off          # disable vm/kvm

# git
t-status        # git status + remotes + recent commits
t-log           # recent commits
t-pull          # pull --ff-only
t-commit "msg"  # stage all + commit
t-push          # push current branch
t-backup        # push main to origin, rond, codeberg
t-pushall       # alias for t-backup

# dns/network
t-dns-relax i   # temp dns relax for interface
t-dns-revert i  # revert dns relax
t-cc            # flush dns cache
netup           # start netbird + tailscaled
netup off       # stop netbird + tailscaled
```

## netbird & tailscale

disabled by default, otherwise it's fine:

```sh
netup        # start
netup off    # stop
```



# Portable shell aliases shared by zsh and bash.
{ homeDir, ... }:
{
  t-edit = "nvim ${homeDir}/Projects/nix/termina";
  t-check = "nix flake check ${homeDir}/Projects/nix/termina";
  t-dry = "sudo nixos-rebuild dry-build --flake ${homeDir}/Projects/nix/termina#termina";
  t-switch = "sudo nixos-rebuild switch --flake ${homeDir}/Projects/nix/termina#termina";
  t-eac = "sudo nixos-rebuild switch --specialisation eac --flake ${homeDir}/Projects/nix/termina#termina";
  t-boot = "sudo nixos-rebuild boot --flake ${homeDir}/Projects/nix/termina#termina";
  t-roll = "sudo nixos-rebuild switch --rollback";
  t-syu = "nix flake update --flake ${homeDir}/Projects/nix/termina && nix flake check ${homeDir}/Projects/nix/termina && sudo nixos-rebuild dry-build --flake ${homeDir}/Projects/nix/termina#termina && sudo nixos-rebuild boot --flake ${homeDir}/Projects/nix/termina#termina";
  t-update = "nix flake update --flake ${homeDir}/Projects/nix/termina";
  t-update-input = "f(){ nix flake lock --update-input \"\${1:?usage: t-update-input <input>}\" ${homeDir}/Projects/nix/termina; }; f";
  t-test = "nix flake check ${homeDir}/Projects/nix/termina && sudo nixos-rebuild dry-build --flake ${homeDir}/Projects/nix/termina#termina";
  t-status = "git -C ${homeDir}/Projects/nix/termina status -sb && echo '--- remotes ---' && git -C ${homeDir}/Projects/nix/termina remote -v && echo '--- recent ---' && git -C ${homeDir}/Projects/nix/termina log --oneline --decorate -5";
  t-log = "git -C ${homeDir}/Projects/nix/termina log --oneline --decorate -10";
  t-push = "git -C ${homeDir}/Projects/nix/termina push";
  t-backup = "f(){ r=0; for remote in origin rond codeberg; do echo \"==> $remote\"; git -C ${homeDir}/Projects/nix/termina push $remote main || r=1; done; return $r; }; f";
  t-pushall = "t-backup";
  t-pull = "git -C ${homeDir}/Projects/nix/termina pull --ff-only";
  # usage: t-commit "message"  (stages tracked changes in termina repo)
  t-commit = "f(){ git -C ${homeDir}/Projects/nix/termina add -A && git -C ${homeDir}/Projects/nix/termina commit -m \"\${1:?usage: t-commit \\\"message\\\"}\"; }; f";
  # strict DNS kept; temporary captive-portal workaround (runtime-only, no rebuild/degrade). usage: t-dns-relax wlan0
  t-dns-relax = "f(){ i=\${1:?usage: t-dns-relax <iface> (nmcli device status)}; sudo resolvectl dns \"$i\" '' && sudo resolvectl dnsovertls \"$i\" no && sudo resolvectl dnssec \"$i\" no && echo relaxed: $i; }; f";
  t-dns-revert = "f(){ i=\${1:?usage: t-dns-revert <iface>}; sudo resolvectl revert \"$i\" && echo reverted: $i; }; f";
  t-cc = "sudo resolvectl flush-caches";
  fixaudio = "systemctl --user restart wireplumber pipewire pipewire-pulse";
  netup = "f(){ case \"\${1:-on}\" in on|enable|start) sudo systemctl start netbird tailscaled ;; off|disable|stop) sudo systemctl stop netbird tailscaled ;; *) echo 'usage: netup [on|off]' ;; esac; }; f";
  cls = "clear";
  ff = "fastfetch";
  hy = "hyfetch";

  # wallpapers (runtime switch, Plasma 6)
  wallpaper-ergo = "plasma-apply-wallpaperimage \"${homeDir}/Pictures/Wallpapers/ergo-proxy-kw9yj7-1920x1080.png\"";
  wallpaper-715139 = "plasma-apply-wallpaperimage \"${homeDir}/Pictures/Wallpapers/715139.jpg\"";
  wallpaper-lain-suburban = "plasma-apply-wallpaperimage \"${homeDir}/Pictures/Wallpapers/lain-suburban-cool-blue-wallhaven-xelyx3.jpg\"";
  wallpaper-overcast-powerlines = "plasma-apply-wallpaperimage \"${homeDir}/Pictures/Wallpapers/overcast-suburban-powerlines-wallhaven-d889yo.jpg\"";
  wallpaper-ergo-ne782l = "plasma-apply-wallpaperimage \"${homeDir}/Pictures/Wallpapers/ergo-proxy-ne782l-2500x1406.jpg\"";
}

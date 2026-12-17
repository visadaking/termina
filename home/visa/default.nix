{
  config,
  pkgs,
  lib,
  inputs,
  osConfig ? { },
  ...
}:
let
  androidComposition = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [ "36" ];
    buildToolsVersions = [
      "35.0.0"
      "36.0.0"
    ];
    cmakeVersions = [ "4.1.2" ];
    includeNDK = true;
    ndkVersions = [ "30.0.16248370" ];
  };
  androidSdk = androidComposition.androidsdk;
in
{
  imports = [
    ./packages.nix
    ./plasma/plasma.nix
    ./plasma/wallpapers.nix
    ./plasma/systemmonitor.nix
    ./plasma/kdeconnect.nix
    ./brave/brave.nix
    ./vesktop/vesktop.nix
    ./nixvim/nixvim.nix
    ./zed/zed.nix
    ./kitty/kitty.nix
    ./ghostty/ghostty.nix
    ./starship/starship.nix
    ./fastfetch/fastfetch.nix
    ./sable/sable.nix
    ./nightcap/nightcap.nix
    ./qbittorrent/qbittorrent.nix
    ./mpv/mpv.nix
    ./zsh
  ];

  home.username = "visa";
  home.homeDirectory = "/home/visa";
  home.stateVersion = "26.11";
  home.enableNixpkgsReleaseCheck = false;

  programs.home-manager.enable = true;

  # shells, aliases, and helpers live in ./zsh

  # dev: neovim configured declaratively via nixvim
  programs.git = {
    enable = true;
    # set identity locally (not committed here): git config --global user.name/user.email
    # or add a private module; keep tokens/credentials out of repo.
    settings = {
      init.defaultBranch = "main";
      pull.rebase = false;
      # read only
      # so git doesn't overwrite the managed file.
      credential.helper =
        let
          credFile = "/run/secrets/git-credentials";
        in
        "!f(){ case \"$1\" in get) git credential-store --file=${credFile} get;; *) exit 0;; esac; }; f";
    };
  };

  # repo remotes
  home.activation.ensureTerminaRemotes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    repo="/home/visa/Projects/nix/termina"
    if [ -d "$repo/.git" ]; then
      ${pkgs.git}/bin/git -C "$repo" remote get-url rond >/dev/null 2>&1 \
        || ${pkgs.git}/bin/git -C "$repo" remote add rond https://git.rond.cc/visa/termina.git
      ${pkgs.git}/bin/git -C "$repo" remote set-url rond https://git.rond.cc/visa/termina.git
      ${pkgs.git}/bin/git -C "$repo" remote get-url codeberg >/dev/null 2>&1 \
        || ${pkgs.git}/bin/git -C "$repo" remote add codeberg https://codeberg.org/visa1337/termina.git
      ${pkgs.git}/bin/git -C "$repo" remote set-url codeberg https://codeberg.org/visa1337/termina.git
    fi
  '';

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # sunshine user service
  systemd.user.services.sunshine = {
    Unit = {
      Description = "Sunshine game streaming host";
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.sunshine}/bin/sunshine";
      Restart = "on-failure";
      RestartSec = 5;
      KillSignal = "SIGINT";
      TimeoutStopSec = 15;
      KillMode = "mixed";
    };
  };

  # sunshine-screen (ddcutil dim/restore; config at ~/.config/sunshine-screen.conf)
  programs.sunshine-screen.enable = true;

  # maidware Project tools
  programs.maid-bt.enable = true;
  # no settings here on purpose: the plasmoid owns ~/.config/maid-watcher/config.json
  services.maid-bt.maidWatcher.enable = true;
  services.maid-bt.wireplumber.enable = true;
  programs.maid-runner.enable = true;

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-aitum-multistream
      obs-multi-rtmp
      obs-vkcapture
      obs-vaapi
      obs-pipewire-audio-capture
      obs-source-record
      obs-vertical-canvas
      obs-teleport
      obs-shaderfilter
      obs-composite-blur
    ];
  };

  # syncthing
  services.syncthing = {
    enable = true;

  };

  # apps (nixpkgs/native). Flatpak is enabled system-wide but no Flatpak apps declared here.
  # default applications (declarative)
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # web browser
      "text/html" = [ "org.ladybird.Ladybird.desktop" ];
      "x-scheme-handler/http" = [ "org.ladybird.Ladybird.desktop" ];
      "x-scheme-handler/https" = [ "org.ladybird.Ladybird.desktop" ];
      "x-scheme-handler/about" = [ "org.ladybird.Ladybird.desktop" ];
      "x-scheme-handler/unknown" = [ "org.ladybird.Ladybird.desktop" ];

      # music player
      "audio/mpeg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/mp4" = [ "org.fooyin.fooyin.desktop" ];
      "audio/flac" = [ "org.fooyin.fooyin.desktop" ];
      "audio/ogg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-vorbis+ogg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-opus+ogg" = [ "org.fooyin.fooyin.desktop" ];
      "audio/wav" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-wav" = [ "org.fooyin.fooyin.desktop" ];
      "audio/aac" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-ms-wma" = [ "org.fooyin.fooyin.desktop" ];
      "audio/x-matroska" = [ "org.fooyin.fooyin.desktop" ];

      # video player
      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/x-msvideo" = [ "mpv.desktop" ];
      "video/quicktime" = [ "mpv.desktop" ];
      "video/x-ms-wmv" = [ "mpv.desktop" ];
      "video/mpeg" = [ "mpv.desktop" ];
      "video/ogg" = [ "mpv.desktop" ];
      "video/mp2t" = [ "mpv.desktop" ];

      # pdf viewer
      "application/pdf" = [ "onlyoffice-desktopeditors.desktop" ];

      # archive manager
      "application/zip" = [ "peazip.desktop" ];
      "application/x-tar" = [ "peazip.desktop" ];
      "application/x-compressed-tar" = [ "peazip.desktop" ];
      "application/x-bzip-compressed-tar" = [ "peazip.desktop" ];
      "application/x-xz-compressed-tar" = [ "peazip.desktop" ];
      "application/x-zstd-compressed-tar" = [ "peazip.desktop" ];
      "application/gzip" = [ "peazip.desktop" ];
      "application/x-bzip2" = [ "peazip.desktop" ];
      "application/x-xz" = [ "peazip.desktop" ];
      "application/zstd" = [ "peazip.desktop" ];
      "application/x-7z-compressed" = [ "peazip.desktop" ];
      "application/vnd.rar" = [ "peazip.desktop" ];
      "application/x-rar" = [ "peazip.desktop" ];
      "application/x-archive" = [ "peazip.desktop" ];
      "application/x-cpio" = [ "peazip.desktop" ];
      "application/x-iso9660-image" = [ "peazip.desktop" ];
    };
  };

  home.packages = [ androidSdk ];

  home.sessionVariables = {
    EDITOR = "nvim";
    BROWSER = "ladybird";
    TERMINAL = "ghostty";
    NH_FLAKE = "$HOME/Projects/nix/termina";
    # disable speech-dispatcher integration in electron wrappers (avoids crashes, thank you discord.)
    NIXOS_SPEECH = "False";
    JAVA_HOME = "${pkgs.jdk17.home}";
    ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
    ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
    ANDROID_NDK_ROOT = "${androidSdk}/libexec/android-sdk/ndk-bundle";
    NDK_HOME = "${androidSdk}/libexec/android-sdk/ndk-bundle";
    GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidSdk}/libexec/android-sdk/build-tools/36.0.0/aapt2";
  };

  # i love electron so much!
  systemd.user.sessionVariables = {
    NIXOS_SPEECH = "False";
  };
}

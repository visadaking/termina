# Root - packaged from official Linux AppImage.
# Installer: https://installer.rootapp.com/installer/Linux/X64/Root.AppImage
#
# The installer URL is a rolling build that Root re-uploads in place, so the
# hash below goes stale and a rebuild fails with a hash mismatch. Refresh it:
#   nix store prefetch-file --json https://installer.rootapp.com/installer/Linux/X64/Root.AppImage
{
  appimageTools,
  fetchurl,
  procps,
}:

let
  pname = "root";
  version = "latest";
  src = fetchurl {
    url = "https://installer.rootapp.com/installer/Linux/X64/Root.AppImage";
    hash = "sha256-9Y9b9Lp600HYVfenVtwzWiA3aqSamwrrLm/BZYDCc+4=";
  };
  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Root is Avalonia and renders its web views through WebKitGTK 4.1, which the
  # AppImage does not bundle, so it shows "Web view runtime unavailable".
  extraPkgs = pkgs: [
    pkgs.procps
    pkgs.webkitgtk_4_1
  ];
  extraBwrapArgs = [ "--symlink ${procps}/bin/ps /bin/ps" ];

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/Root.desktop $out/share/applications/root.desktop
    install -Dm444 ${appimageContents}/Root.png $out/share/icons/hicolor/512x512/apps/root.png
    install -Dm444 ${appimageContents}/Root.png $out/share/pixmaps/root.png
    chmod +w $out/share/applications/root.desktop
    substituteInPlace $out/share/applications/root.desktop \
      --replace-fail 'Exec=Root' 'Exec=root' \
      --replace-fail 'Icon=Root' 'Icon=root'
  '';

  meta = {
    description = "Root communications app";
    homepage = "https://rootapp.com";
    mainProgram = "root";
    platforms = [ "x86_64-linux" ];
  };
}

{
  lib,
  stdenv,
  fetchurl,
  brotli,
  autoPatchelfHook,
  makeWrapper,
  libxkbcommon,
  glib,
  nspr,
  nss,
  dbus,
  cups,
  expat,
  mesa,
  libx11,
  libxext,
  cairo,
  pango,
  systemd,
  libxcomposite,
  libxdamage,
  libxfixes,
  libxrandr,
  at-spi2-atk,
  atk,
  alsa-lib,
  libdrm,
  vulkan-loader,
  wayland,
  libpulseaudio,
  libva,
  fontconfig,
  freetype,
  gtk3,
}:

# Discord Phoenix, Discord's native Rust client (alpha / Nitro early access).
# Official Linux tarball, brotli-compressed, from Discord's own CDN.
#
# to bump: curl -fsSL "https://updates.discord.com/distributions/phoenix/manifests/latest?channel=development&platform=linux&arch=x64"
# then take full.host_version / full.url / full.package_sha256.
stdenv.mkDerivation {
  pname = "discord-phoenix";
  version = "2.0.101081";

  src = fetchurl {
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/2.0.101081/full.distro";
    hash = "sha256-K+P726PTtGfe2AYHEwbVYcjPT+GEY6wFbSVZkd6wTLY=";
  };

  nativeBuildInputs = [
    brotli
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    libxkbcommon
    glib
    nspr
    nss
    dbus
    cups
    expat
    mesa
    libx11
    libxext
    cairo
    pango
    systemd
    libxcomposite
    libxdamage
    libxfixes
    libxrandr
    at-spi2-atk
    atk
    alsa-lib
    libdrm
    vulkan-loader
    wayland
    libpulseaudio
    fontconfig
    freetype
    gtk3
  ];

  unpackPhase = ''
    runHook preUnpack
    brotli -dc "$src" | tar -xf - --no-same-owner
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt/discord-phoenix"
    cp -a files/. "$out/opt/discord-phoenix/"

    makeWrapper "$out/opt/discord-phoenix/bin/discord-phoenix" "$out/bin/discord-phoenix" \
      --prefix LD_LIBRARY_PATH : "$out/opt/discord-phoenix/lib/discord-phoenix:$out/opt/discord-phoenix/lib/discord-phoenix/modules/discord_cef-0/discord_cef:${lib.makeLibraryPath [
        wayland
        vulkan-loader
        mesa
        libpulseaudio
        libva
        alsa-lib
        libdrm
        gtk3
      ]}" \
      --set-default LIBVA_DRIVERS_PATH /run/opengl-driver/lib/dri \
      --run 'if [ -z "''${VK_DRIVER_FILES:-}''${VK_ICD_FILENAMES:-}" ] && [ -d /run/opengl-driver/share/vulkan/icd.d ]; then VK_DRIVER_FILES=$(printf "%s:" /run/opengl-driver/share/vulkan/icd.d/*.json); export VK_DRIVER_FILES="''${VK_DRIVER_FILES%:}"; fi'

    install -d "$out/share/applications"
    cat > "$out/share/applications/discord-phoenix.desktop" <<'EOF'
    [Desktop Entry]
    Name=Discord Phoenix
    Comment=Discord's native client
    Exec=discord-phoenix %U
    Icon=discord
    Terminal=false
    Type=Application
    Categories=Network;InstantMessaging;
    StartupWMClass=discord-phoenix
    EOF

    runHook postInstall
  '';

  meta = {
    description = "Discord Phoenix, Discord's native Rust client (alpha)";
    homepage = "https://discord.com";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "discord-phoenix";
  };
}

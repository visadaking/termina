{
  config,
  pkgs,
  lib,
  ...
}:
{
  # brave home manager
  # profile data is in (~/.config/BraveSoftware/Brave-Browser/) DO NOT FORGET TO BACKUP THIS!
  programs.brave = {
    enable = true;
    package = pkgs.brave;

    # chrome web store extension IDs
    extensions = [
      { id = "ammjkodgmmoknidbanneddgankgfejfh"; } # 7TV
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; } # Dark Reader
      { id = "plhdclenpaecffbcefjmpkkbdpkmhhbj"; } # Discrub
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeePassXC
      { id = "kolhjbddamlepljhchmgmlabaanmpegk"; } # Librezam
      { id = "gebbhagfogifgggkldgodflihgfeippi"; } # Return YouTube Dislike
      { id = "mnjggcdmjocbbbhaepdhchncahnbgone"; } # SponsorBlock
      { id = "jinjaccalgkegednnccohejagnlnfdag"; } # Violentmonkey
    ];

    commandLineArgs = [
      "--disable-features=AutofillSavePaymentMethods,BraveVPN,BraveRewards"
      "--enable-features=WebUIDarkMode"
      "--force-dark-mode"
    ];
  };

  # managed policies are set system-wide in modules/nixos/brave.nix
  # (/etc/brave/policies/managed/termina.json). please make sure that you verify rules in
  # brave://policy

  # guide for the theme brave://extensions -> Developer mode -> Load unpacked -> ~/.local/share/brave-themes/termina-catppuccin-mocha-miku
  xdg.dataFile."brave-themes/termina-catppuccin-mocha-miku/manifest.json".source =
    ../../../assets/brave/termina-catppuccin-mocha-miku/manifest.json;
}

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
      { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # uBlock Origin
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; } # Dark Reader
      { id = "mnjggcdmjocbbbhaepdhchncahnbgone"; } # SponsorBlock
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeePassXC-Browser
      { id = "dhdgffkkebhmkfjojejmpbldmpobfkfo"; } # Tampermonkey
      { id = "gebbhagfogifgggkldgodflihgfeippi"; } # Return YouTube Dislike
    ];

    commandLineArgs = [
      "--disable-features=AutofillSavePaymentMethods,BraveVPN,BraveRewards"
      "--enable-features=WebUIDarkMode"
      "--enable-blink-features=MiddleClickAutoscroll"
      "--force-dark-mode"
    ];
  };

  # Managed policies are set system-wide in modules/nixos/brave.nix
  # (/etc/brave/policies/managed/termina.json). please make sure that you verify rules in
  # brave://policy

  # Declarative Brave/Chromium theme based on the Catppuccin Mocha, Miku NB colors (no animation/images).
  # Load once: brave://extensions -> Developer mode -> Load unpacked -> ~/.local/share/brave-themes/termina-catppuccin-mocha-miku
  xdg.dataFile."brave-themes/termina-catppuccin-mocha-miku/manifest.json".source =
    ../../../assets/brave/termina-catppuccin-mocha-miku/manifest.json;
}

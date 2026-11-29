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
      "--force-dark-mode"
    ];
  };

  # Managed policies are set system-wide in modules/nixos/brave.nix
  # (/etc/brave/policies/managed/termina.json). please make sure that you verify rules in
  # brave://policy
}

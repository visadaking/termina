{ ... }:
{
  # brave managed policies + home/visa/brave/brave.nix.
  environment.etc."brave/policies/managed/termina.json".text = builtins.toJSON {
    # telemetry
    MetricsReportingEnabled = false;
    UrlKeyedAnonymizedDataCollectionEnabled = false;
    FeedbackSurveysEnabled = false;
    BraveP3AEnabled = false;
    BraveStatsPingEnabled = false;
    BraveWebDiscoveryEnabled = false;

    # shields / privacy defaults (balanced)
    DefaultBraveFingerprintingV2Setting = 3;
    DefaultBraveAdblockSetting = 2;

    # crypto slop
    BraveRewardsDisabled = true;
    BraveWalletDisabled = true;
    BraveVPNDisabled = true;
    BraveAIChatEnabled = false;
    BraveNewsDisabled = true;
    BraveTalkDisabled = true;

    # features off
    BackgroundModeEnabled = false;
    TorDisabled = true;
    BraveSpeedreaderEnabled = false;
    BraveWaybackMachineEnabled = false;
    BraveLocalAIEnabled = false;

    # memory saver (balanced)
    HighEfficiencyModeEnabled = true;
    MemorySaverModeSavings = 1;

    # settings
    DefaultSearchProviderEnabled = true;
    DefaultSearchProviderName = "Startpage";
    DefaultSearchProviderSearchURL = "https://www.startpage.com/sp/search?query={searchTerms}";
    DefaultSearchProviderSuggestURL = "https://www.startpage.com/osuggestions?q={searchTerms}";
    PasswordManagerEnabled = false;
    # deprecated by Chromium but still applied by Brave; replacement (AutofillSettings) is not reliably supported yet
    AutofillAddressEnabled = false;
    AutofillCreditCardEnabled = false;
    TranslateEnabled = false;
    SpellcheckEnabled = true;
    PromptForDownloadLocation = false;
    RestoreOnStartup = 1;
    HttpsOnlyMode = "force_enabled";
    PromotionsEnabled = false;
    SearchSuggestEnabled = false;
    BraveDeAmpEnabled = true;
  };
}

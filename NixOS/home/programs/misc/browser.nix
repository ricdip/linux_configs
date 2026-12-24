{ config, ... }:
{
  # preferred browser
  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";

    # Enterprise policies: enforced on every profile WITHOUT managing
    # profiles.ini, so existing bookmarks/history/extensions are untouched.
    policies = {
      DNSOverHTTPS = {
        Enabled = false;
        Locked = true;
      };

      DisableFirefoxStudies = true;
      DisablePocket = true;

      EnableTrackingProtection = {
        Value = true;
        Locked = false;
        Cryptomining = true;
        Fingerprinting = true;
      };

      FirefoxHome = {
        Search = true;
        TopSites = true;
        SponsoredTopSites = false;
        Pocket = false;
        SponsoredPocket = false;
        Snippets = false;
        Highlights = false;
      };

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        UrlbarInterventions = false;
        SkipOnboarding = true;
        MoreFromMozilla = false;
      };

      DontCheckDefaultBrowser = true;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
    };

    # Reuse the existing on-disk profile (path = its current directory name),
    # so bookmarks/logins/history/extensions are preserved; Home Manager only
    # layers a user.js on top.
    profiles.default = {
      id = 0;
      isDefault = true;
      path = "36kvyttf.default";
      settings = {
        "datareporting.healthreport.uploadEnabled" = false;
        "datareporting.usage.uploadEnabled" = true; # daily usage ping (DAU) kept ON
        "toolkit.telemetry.enabled" = false;
        "toolkit.telemetry.unified" = false;
        "toolkit.telemetry.archive.enabled" = false;
        "app.normandy.enabled" = false;

        "browser.search.suggest.enabled" = false; # no search suggestions
        "browser.formfill.enable" = false; # no form autofill history

        "network.trr.mode" = 5; # DoH explicitly off (redundant with the policy)
        "network.prefetch-next" = false;
        "network.dns.disablePrefetch" = true;
        "network.predictor.enabled" = false;
        "browser.send_pings" = false;
        "beacon.enabled" = false;
        "dom.security.https_only_mode" = true;

        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
      };
    };
  };
}

# Copied from laptop repo (nixos) modules/apps/firefox.nix 2026-12-09 — never import across repos.
{ lib, ... }:
{
  # Default for links; else the pick was arbitrary (landed on Brave).
  xdg.mime.defaultApplications = lib.genAttrs [
    "text/html" "application/xhtml+xml"
    "x-scheme-handler/http" "x-scheme-handler/https"
  ] (_: "firefox.desktop");

  programs.firefox = {
    enable = true;
    policies = {
      DisableFormHistory = true;
      SanitizeOnShutdown = {
        Cache = true;
        Cookies = true;
        Downloads = true;
        FormData = true;
        History = true;
        Sessions = true;
        SiteSettings = false;
        OfflineApps = true;
        Locked = true;
      };

      # Package-level policy → every profile, no state to sync.
      # force_installed = not removable (normal_installed to allow).
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
          # Answers "Run in Private Windows" for every profile; private
          # windows are common here, uBlock would be silently absent.
          private_browsing = true;
        };
      };
    };
    # Locked policy Preferences (preferencesStatus default) → every profile,
    # greyed out in about:preferences.
    preferences = {
      "places.history.enabled" = false;
      "privacy.sanitize.sanitizeOnShutdown" = true;

      # Empty address-bar dropdown (top sites, trending, engine suggestions =
      # queries to the search engine). Names checked against
      # browser/omni.ja preferences/config/search.mjs.

      # Settings → Search → Search engine suggestions (first two = the one
      # "Show search suggestions" checkbox).
      "browser.search.suggest.enabled" = false;
      "browser.urlbar.suggest.searches" = false;
      "browser.search.suggest.enabled.private" = false;
      "browser.urlbar.showSearchSuggestionsFirst" = false;
      "browser.urlbar.suggest.trending" = false;

      # Settings → Search → Address Bar: no local completion either. The one
      # costly entry — re-enable suggest.bookmark/openpage if too blunt.
      "browser.urlbar.suggest.history" = false;
      "browser.urlbar.suggest.bookmark" = false;
      "browser.urlbar.suggest.openpage" = false;
      "browser.urlbar.suggest.topsites" = false;
      "browser.urlbar.suggest.recentsearches" = false;
      "browser.urlbar.suggest.engines" = false;
      "browser.urlbar.suggest.quickactions" = false;

      # Keep the URL in the bar on results pages, not the query.
      "browser.urlbar.showSearchTerms.enabled" = false;
    };
  };
}

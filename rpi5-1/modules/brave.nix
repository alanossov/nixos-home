# Copied from laptop repo (nixos) modules/apps/brave.nix 2026-12-09. Brave = unfree → allowUnfreePredicate in configuration.nix.
# Brave matching ./firefox.nix: no history, nothing volunteered in the address
# bar, wiped at shutdown. Chromium policy dir /etc/brave/policies (confirmed for
# this build). "managed" = locked (greyed out; listed in brave://policy).
# System-wide → every profile, no home-manager drift.
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.brave ];

  environment.etc."brave/policies/managed/aleks.json".text = builtins.toJSON {
    # ---- History ---------------------------------------------------------
    # = places.history.enabled = false. Makes most entries below redundant;
    # listed anyway so re-enabling history doesn't bring suggestions back.
    SavingBrowserHistoryDisabled = true;

    # ---- Clear on exit ---------------------------------------------------
    # SanitizeOnShutdown analogue; runs on last-window close, not crash/SIGKILL.
    # site_settings kept (as Firefox SiteSettings = false): else re-grant camera
    # every call. password_signin wipes saved passwords, intended (KeePassXC).
    ClearBrowsingDataOnExitList = [
      "password_signin"
      "browsing_history"
      "download_history"
      "cookies_and_other_site_data"
      "cached_images_and_files"
      "autofill"
      "hosted_app_data"
    ];

    # ---- Nothing volunteered ---------------------------------------------

    # No keystrokes sent to the search engine.
    SearchSuggestEnabled = false;

    # No save-password bubble or password manager.
    PasswordManagerEnabled = false;
    # No breach check (sends credential hash to a server).
    PasswordLeakDetectionEnabled = false;

    # No address/card save or form autofill (= DisableFormHistory).
    AutofillAddressEnabled = false;
    AutofillCreditCardEnabled = false;

    # No default-browser bar, no post-update promo tab.
    DefaultBrowserSettingEnabled = false;
    PromotionalTabsEnabled = false;

    # Plain error page; "did you mean" sends the URL upstream.
    AlternateErrorPagesEnabled = false;

    # Telemetry — same class: unrequested requests leaving the machine.
    MetricsReportingEnabled = false;
    UrlKeyedAnonymizedDataCollectionEnabled = false;
  };
}

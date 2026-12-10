# XFCE + LightDM on X11 — choice: ../../docs/desktop.md. Xorg → vc4 (card1, not
# v3d card0) via nixos-raspberrypi display-vc4 (PrimaryGPU OutputClass).
{ pkgs, ... }:
{
  services.xserver = {
    enable = true;
    desktopManager.xfce.enable = true;
    displayManager.lightdm.enable = true;
    # us + ru; Meta+Space toggles (same key as the laptop's KDE).
    xkb = { layout = "us,ru"; options = "grp:win_space_toggle"; };
  };
  services.displayManager.defaultSession = "xfce";

  # Browsers need sound.
  services.pipewire = { enable = true; pulse.enable = true; alsa.enable = true; };

  # Panel layout indicator: Panel → Add New Items → Keyboard Layouts.
  environment.systemPackages = [ pkgs.xfce.xfce4-xkb-plugin ];
}

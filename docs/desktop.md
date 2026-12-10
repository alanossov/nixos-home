# Pi 5 desktop: choice

2026-12-04. Goal: lighter than Plasma, declarative via NixOS + home-manager, works on Pi 5 VC4/V3D (Mesa, `display-vc4` module).

## Options

| | NixOS option | home-manager | Wayland | weight | notes |
|---|---|---|---|---|---|
| **XFCE** | `services.xserver.desktopManager.xfce.enable` + LightDM | `xfconf.settings` (any xfconf property) | no (X11; Xorg on VC4 modesetting is the wiki-supported path) | low | full DE: panel, file manager, settings GUI. Mature. |
| **labwc** | `programs.labwc.enable` | `wayland.windowManager.labwc` (`rc`, `menu`, `autostart`, `environment`) — strong | yes | lowest | what Raspberry Pi OS ships. Compositor only: add panel (waybar/sfwbar), launcher, notifications yourself. |
| LXQt | `services.xserver.desktopManager.lxqt.enable` | none dedicated (raw `xdg.configFile`) | partial (LXQt 2.x on labwc/kwin) | low | weak declarative story. |
| Sway | `programs.sway.enable` | `wayland.windowManager.sway` — strong | yes | lowest | tiling; same DIY as labwc. |
| Wayfire | `programs.wayfire.enable` | `wayland.windowManager.wayfire` | yes | low | RPi OS used it 2023–24, then dropped for labwc. |
| COSMIC | `services.desktopManager.cosmic.enable` | none mature | yes | medium-high | too heavy for the goal. |
| GNOME / Plasma | — | — | yes | high | excluded: weight. |

NixOS option names evaluated against nixos-26.05 (laptop repo, 2026-12-04); `services.desktopManager.xfce` doesn't exist there. Recheck on 26.11: `nh search options <name>`.

## Recommendation

Implemented 2026-12-09: XFCE, `rpi5-1/modules/desktop.nix`. No home-manager `xfconf.settings` yet.

**XFCE**, unless the box ends up mostly headless.

- Full desktop out of the box; little to assemble.
- `xfconf.settings` covers panel, keyboard, theme, power — real home-manager support, unlike LXQt.
- X11 on VC4 is the best-trodden Pi path on NixOS.

Second choice **labwc** — if Wayland matters or the box stays kiosk-ish. Best home-manager module of the lot, matches RPi OS upstream, but panel/launcher/notifications are hand-assembled.

## Sketch (XFCE)

```nix
# NixOS
services.xserver.enable = true;
services.xserver.desktopManager.xfce.enable = true;
services.displayManager.defaultSession = "xfce";
services.xserver.displayManager.lightdm.enable = true;

# home-manager (users.aleks)
xfconf.settings = {
  xsettings."Net/ThemeName" = "Adwaita-dark";
  xfce4-session."general/LockCommand" = "";
};
```

Caveat: xfconf writes on activation; GUI changes not in `xfconf.settings` survive but aren't declarative. Same trade-off as plasma-manager on the laptop, smaller blast radius.

# rpi5-1

Raspberry Pi 5, unit 1. Main home box. `/etc/nixos` → this directory.

Users:

| user | sudo | SSH |
|---|---|---|
| `aleks` | yes | yes, key only — remote updates |
| `allan` | yes | no (`AllowUsers`) |
| `root` | — | no |

- Install: `../docs/rpi5-install.md`
- GUI: `../docs/desktop.md`
- Config: pending — initial config from the Pi gets copied here, then adjusted.

Refs:
- https://wiki.nixos.org/wiki/NixOS_on_ARM/Raspberry_Pi_5
- https://github.com/nvmd/nixos-raspberrypi
- https://github.com/pdg137/pi5-nixos-setup (worked example on nixos-raspberrypi)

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
- Config: `flake.nix` + `configuration.nix` (minimal, no GUI yet). `hardware-configuration.nix` generated 2026-12-09 with `--no-filesystems`; fileSystems by label in `configuration.nix`.
- Network: LAN `10.1.1.134` (installer, DHCP), Tailscale (`services.tailscale`, joined by hand: `sudo tailscale up`), mDNS `rpi5-1.local`.
- Hardware: Pi 5 Model B Rev 1.0, 8 GB RAM, 64 GB microSD. SD partitions `FIRMWARE` (vfat 1G) + `NIXOS_SD` (ext4).
- Installed from nixos-raspberrypi installer (`main` @ 7920be4, nixos 26.05.20261118.3457b69, kernel 6.18.59).

Refs:
- https://wiki.nixos.org/wiki/NixOS_on_ARM/Raspberry_Pi_5
- https://github.com/nvmd/nixos-raspberrypi
- https://github.com/pdg137/pi5-nixos-setup (worked example on nixos-raspberrypi)

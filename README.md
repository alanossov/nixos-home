# nixos-home

NixOS configs for home machines. One flake per host directory; `/etc/nixos` on each host symlinks to its directory. Rules for agents: `AGENTS.md`.

## Hosts

| dir | machine | status |
|---|---|---|
| [`rpi5-1/`](rpi5-1/README.md) | Raspberry Pi 5 | installing (26.11) |

## Docs

| doc | what |
|---|---|
| [`docs/rpi5-install.md`](docs/rpi5-install.md) | Pi 5: SD card, first boot, nh, SSH, remote updates |
| [`docs/desktop.md`](docs/desktop.md) | GUI choice for the Pi: options compared, recommendation |

# AGENTS.md

NixOS configs for home machines. Separate from the work/laptop repo (`/home/aleks/data/projects/personal/repos/nixos`) on purpose: different arch (aarch64), different needs. Borrow ideas from there, never import from it.

`README.md` = index; `docs/` = how-tos and decisions. Read both before changing anything.

## Layout

One self-contained flake per machine, in its own directory. No shared modules dir until a second machine actually shares something (Pi = aarch64 + vendor kernel; a future desktop = x86_64 — little overlap expected).

```
<host>/              = /etc/nixos on that host (symlink)
  flake.nix          inputs + nixosConfigurations.<host>
  flake.lock         per host
  configuration.nix  (or modules/ once it grows)
  hardware-configuration.nix   generated on the machine, never hand-edited
  README.md          host facts: hardware, install date, quirks
docs/                cross-host docs
```

Hosts:

| dir / attribute / hostname | machine | stateVersion |
|---|---|---|
| `rpi5-1` | Raspberry Pi 5, unit 1 | 26.05 (installed on 26.05, 2026-12) |

Naming: `<model><variant>-<unit>` — same rule as the laptop repo's README.md. Name the hardware, not the role. Always `-1`.

## Hard rules

1. **No `git commit` / `git push` without an explicit, in-the-moment go.** Editing and staging fine.
2. **Never hand-edit `hardware-configuration.nix`.** Regenerate on the machine: `nixos-generate-config --show-hardware-config`.
3. **Never change `system.stateVersion` / `home.stateVersion`.** Install release, not a version to track.
4. **You cannot switch.** Needs sudo + TTY on the target. Build/eval, then hand over the command.
5. **Keep SSH working.** Pi is updated remotely. Any change touching `services.openssh`, users, `authorizedKeys`, networking, firewall: say so explicitly in the hand-over and recommend `nh os test` (no boot entry) before `switch`.

## Before you edit

- New `.nix` files must be `git add`-ed (flake source = git tree; untracked = silently absent). Flake in a subdir works; same rule.
- Use `nh`. `nixos-rebuild` only as fallback (first install, nh missing).
- This laptop is x86_64 without aarch64 binfmt: `nix build` of the Pi toplevel here fails/needs emulation. Eval works:

```bash
cd rpi5-1
nix eval --raw '.#nixosConfigurations.rpi5-1.config.networking.hostName'
nix eval --raw '.#nixosConfigurations.rpi5-1.config.system.build.toplevel.drvPath'
```

Same `drvPath` before/after = refactor changed nothing.

## Hand over

On the Pi (ssh in; repo cloned there, `/etc/nixos` → `<clone>/rpi5-1`, `NH_FLAKE` set):

```
ssh aleks@rpi5-1
nh os switch          # or: nh os test, then switch
```

Remote from the laptop (builds on the Pi): `docs/rpi5-install.md` § Updating.

## Gotchas

- `nixos-raspberrypi` cache only has kernels built on *its* nixpkgs rev → our `nixpkgs.follows = "nixos-raspberrypi/nixpkgs"`. Never point nixpkgs elsewhere or reverse the follows: vendor kernel + ZFS compile (hours). Release moves happen when they move. `docs/rpi5-install.md` § nixpkgs pin.
- Generic aarch64 ISO (`nixos-graphical-…-aarch64-linux.iso`) is EFI/GRUB only — no Pi firmware, no U-Boot. Doesn't boot a stock Pi 5.

## Conventions

- Docs and comments Honey-terse (`honey:honey` skill): keep *why*, what was tried/rejected, dates; drop filler. Commands, paths, identifiers exact. Bullets/tables over prose.
- A change reversing an earlier decision updates the comment/doc that recorded it.
- New doc in `docs/` → add a line to the index in `README.md`.

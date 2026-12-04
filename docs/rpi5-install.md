# Raspberry Pi 5: install NixOS

Written 2026-12-04, before the first install. Marked **verify** = not yet confirmed on hardware; fix this doc when it is.

## The downloaded ISO won't boot

`~/Downloads/nixos-graphical-26.11.838.ddb397fda8b2-aarch64-linux.iso` checked (2026-12-04): only `EFI/BOOT/BOOTAA64.EFI` + GRUB, kernels 6.18.66 / 7.3.7. No `config.txt`, no Pi firmware, no U-Boot. Pi 5 EEPROM boots Pi firmware, not UEFI. UEFI shim for Pi 5 (`worproject/rpi5-uefi`) archived Feb 2025, broken on D0 boards / new EEPROM → not an option. **Don't flash the ISO.**

## Paths

| | A: nixos-raspberrypi installer (**recommended**) | B: official SD image |
|---|---|---|
| source | https://github.com/nvmd/nixos-raspberrypi | Hydra `nixos.sd_image` aarch64, release-26.11 |
| kernel | Pi vendor kernel, prebuilt in their cachix | mainline (Pi 5 support partial) or nixos-hardware vendor kernel built on the Pi |
| boot | Pi firmware → kernel directly (`kernel` bootloader) | Pi firmware → U-Boot → extlinux |
| proven | pdg137/pi5-nixos-setup does exactly this | wiki: works from unstable; 26.05 lacked Pi 5 boot files |
| laptop needs | aarch64 emulation to build the image | nothing |

A chosen: one flake for installer and system, cached kernel, GPU (`display-vc4`) module, maintained for Pi 5.

## Hardware prep

- Official 27 W USB-C PSU (5 V/3 A boots but limits USB current).
- Active cooler — throttles without one.
- microSD ≥ 16 GB (8 GB is the floor).
- Boot from SD. NVMe *boot* unsupported with stock U-Boot as of 2026-07; root on NVMe with boot on SD is possible later.
- EEPROM: update once with Raspberry Pi Imager → "Misc utility images → Bootloader → SD Card Boot" if the Pi was bought long ago. **verify** needed at all.

## A1. Laptop: enable aarch64 emulation (one-time)

Laptop has no aarch64 binfmt (`/proc/sys/fs/binfmt_misc/` checked 2026-12-04). Add to the **laptop** repo (`/home/aleks/data/projects/personal/repos/nixos`, e.g. `modules/system.nix`), then `nh os switch`:

```nix
boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
# Required too: flake nixConfig (--accept-flake-config) is ignored for
# non-trusted users → without these, kernel + ZFS compile under qemu (hours;
# 385 drvs vs 309 small ones with cache, checked 2026-12-04).
nix.settings.extra-substituters = [ "https://nixos-raspberrypi.cachix.org" ];
nix.settings.extra-trusted-public-keys = [
  "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
];
```

Done 2026-12-04 in `hosts/sb14-1/default.nix`, marked Temporary. Check before building: `nix build --dry-run .#installerImages.rpi5 | grep linux_rpi` → kernel under "will be fetched", not "will be built". Remove all three after flashing.

Skip this if building the image elsewhere / using path B.

## A2. Build the installer image

```bash
git clone https://github.com/nvmd/nixos-raspberrypi ~/tmp/nixos-raspberrypi   # or: nix flake clone
cd ~/tmp/nixos-raspberrypi
git checkout main          # README: main = stable; default branch is develop
# optional: put your SSH pubkey where it says "# YOUR SSH PUB KEY HERE #"
nix --accept-flake-config build .#installerImages.rpi5
ls result/sd-image/
```

Expect `*.img.zst`. 2026-12-04 build: `main` @ 7920be4, nixpkgs **nixos-26.05** (their pin), kernel `linux_rpi-bcm2712-6.18.59`. Installer being 26.05 is fine; our config picks the release.

Key injection used: `sed -i "s|# YOUR SSH PUB KEY HERE #|\"$(cat ~/.ssh/id_ed25519.pub)\"|" flake.nix` (fills root + `nixos`).

Check the latest release first (https://github.com/nvmd/nixos-raspberrypi/releases, v1.20261108.0 at time of writing): if it ships a prebuilt rpi5 image, use that instead and skip A1/A2.

## A3. Flash

Find the card — **wrong device = wiped disk**:

```bash
lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS   # SD reader usually /dev/mmcblk0 or a USB sdX
```

```bash
zstd -dc result/sd-image/*.img.zst | sudo dd of=/dev/<SD-DEVICE> bs=4M conv=fsync status=progress
```

(Or decompress with `zstd -d` and use Raspberry Pi Imager → "Use custom".)

## A4. First boot

1. Card in, HDMI + keyboard (or ethernet only, if a pubkey was baked in).
2. Installer prints randomly generated credentials on screen. Root partition auto-expands. mDNS on.
3. Wi-Fi if no cable: `iwctl` → `station wlan0 connect <ssid>` → `exit`.
4. From the laptop: `ssh root@<ip>` (IP shown on screen / router).

The installer *is* the running system — you don't `nixos-install` to another disk; you switch it to our config (A6).

## A5. Capture initial config into this repo

On the Pi:

```bash
nixos-generate-config --show-hardware-config > /tmp/hardware-configuration.nix
lsblk -o NAME,LABEL,FSTYPE,MOUNTPOINTS      # note labels of /boot/firmware and /
cat /etc/nixos/*.nix 2>/dev/null            # if the installer left any
```

Copy them to `rpi5-1/` here (scp to laptop), commit. Note: nixos-raspberrypi may set fileSystems itself; installer image labels (flashed 2026-12-04): `FIRMWARE` (vfat, 1G, `/boot/firmware`) and `NIXOS_SD` (ext4, `/`, grows on first boot) — same as pdg137.

## A6. Minimal config (target for rpi5-1/)

Starting point — adjust after A5. Option names per nixos-raspberrypi README 2026-11.

`rpi5-1/flake.nix`:

```nix
{
  description = "rpi5-1";

  nixConfig = {
    extra-substituters = [ "https://nixos-raspberrypi.cachix.org" ];
    extra-trusted-public-keys = [ "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI=" ];
  };

  inputs = {
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
    # Their exact nixpkgs rev → kernel always in their cache. See § nixpkgs pin.
    nixpkgs.follows = "nixos-raspberrypi/nixpkgs";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixos-raspberrypi, home-manager, ... }@inputs: {
    nixosConfigurations.rpi5-1 = nixos-raspberrypi.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ({ nixos-raspberrypi, ... }: {
          imports = with nixos-raspberrypi.nixosModules; [
            raspberry-pi-5.base
            raspberry-pi-5.page-size-16k
            raspberry-pi-5.display-vc4
          ];
        })
        ./configuration.nix
        home-manager.nixosModules.home-manager
        { home-manager.useGlobalPkgs = true; home-manager.useUserPackages = true; }
      ];
    };
  };
}
```

`rpi5-1/configuration.nix` essentials:

```nix
{ pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  networking.hostName = "rpi5-1";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Tallinn";
  boot.loader.raspberry-pi.bootloader = "kernel";   # README: recommended for new installs

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "aleks" ];   # lets remote builds/copies from the laptop work
  };

  # aleks: sudo + SSH (key only). allan: sudo, local login only. root: no SSH.
  users.users.aleks = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAA… aleks@sb14-1" ];
  };
  users.users.allan = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "aleks" ];   # allan has a password but must not SSH
    };
  };
  services.avahi = { enable = true; nssmdns4 = true; publish = { enable = true; addresses = true; }; };  # ssh aleks@rpi5-1.local

  programs.nh = {
    enable = true;
    flake = "/home/aleks/nixos-home/rpi5-1";   # wherever the repo is cloned on the Pi
    clean = { enable = true; extraArgs = "--keep 5 --keep-since 7d"; };   # SD space is small
  };

  environment.systemPackages = with pkgs; [ git vim htop ];

  system.stateVersion = "26.05";   # install release; never bump
}
```

**Before the first switch: set a password for `aleks` or keep root SSH working** — `PasswordAuthentication = false` + no key = locked out. Add the key, test `ssh aleks@<ip>` in a second terminal before closing the root session.

## A7. Switch to it

On the Pi (nh not installed yet → `nixos-rebuild`):

```bash
nix-shell -p git
git clone <this repo> /home/aleks/nixos-home    # after aleks exists, or clone as root and chown later
cd /home/aleks/nixos-home/rpi5-1
nixos-rebuild switch --flake .#rpi5-1 --accept-flake-config
passwd aleks; passwd allan    # sudo needs them; allan logs in locally with it
ln -sfn /home/aleks/nixos-home/rpi5-1 /etc/nixos   # replaces the installer's /etc/nixos — back it up first
reboot
```

Alternative from the laptop (pdg137 flow, builds via emulation unless `--build-host`):

```bash
nixos-rebuild switch --flake .#rpi5-1 --target-host root@<ip> --build-host root@<ip>
```

## Updating (after install)

Normal: ssh in, update there.

```bash
ssh aleks@rpi5-1.local
cd ~/nixos-home && git pull
nh os switch            # nh os switch -u = also bump flake.lock
```

From the laptop with nh (builds on the Pi, no emulation):

```bash
cd rpi5-1
nh os switch . -H rpi5-1 --target-host aleks@rpi5-1.local --build-host aleks@rpi5-1.local
```

Remote sudo prompt: nh 4.4 `-e passwordless` needs `NOPASSWD` sudo on the Pi; otherwise it prompts. **verify** which works; prefer the ssh-in flow until then.

Risky changes (SSH, network, users): `nh os test` first — reboot recovers the old generation if it locks you out. Boot menu for older generations needs a screen; keep HDMI reachable.

## nixpkgs pin

nixos-raspberrypi pins its own nixpkgs (`main` @ 7920be4, 2026-11-20: `nixos-26.05`). Its cachix only has kernels built against *that exact rev*.

Decision 2026-12-04: **stay on their pin** (26.05) — `nixpkgs.follows = "nixos-raspberrypi/nixpkgs"`. One nixpkgs, cache always hits; `nix flake update` moves both in lockstep. Same-branch `nixos-raspberrypi.inputs.nixpkgs.follows = "nixpkgs"` rejected: our lock's 26.05 rev ≠ theirs → kernel hash differs → compile.

Going to 26.11 early (rejected for now): `--override-input nixpkgs github:NixOS/nixpkgs/nixos-26.11` dry-run 2026-12-04 → `linux_rpi-bcm2712-6.18.59` + `zfs-kernel` under "will be built", 698 drvs.

Moving to 26.11 later — once their releases say the pin moved (they took ~2 months for 26.05):
1. `nix flake update` (lockstep; nothing else to edit) — home-manager URL → `release-26.11` too.
2. `nix build --dry-run .#nixosConfigurations.rpi5-1.config.system.build.toplevel | grep linux_rpi` → must be "will be fetched".
3. On the Pi: `nh os boot`, reboot. Old generation stays in the boot menu.
4. `system.stateVersion` stays `26.05`.

Note: their README says configs taking nixpkgs from the flake must set `system.stateVersion` explicitly — done above.

## Path B (fallback): official SD image

1. Download from https://hydra.nixos.org/job/nixos/release-26.11/nixos.sd_image.aarch64-linux (latest successful build → `.img.zst`).
2. Flash as A3. Boots via U-Boot/extlinux. **verify** Pi 5 boot files present in 26.11 (wiki: missing in 26.05, present in unstable).
3. Config: `nixos-hardware.nixosModules.raspberry-pi-5` (vendor kernel, not in cache.nixos.org → builds on the Pi) or mainline kernel (incomplete Pi 5 support).

## Known issues (wiki, 2026-07)

- HDMI: `vc4-kms-v3d` overlay (not `-pi5`); Xorg uses VC4 modesetting.
- Serial console `/dev/ttyAMA10`; off by default (ghost input interrupts U-Boot).
- RP1 DPI / composite / DSI: untested.

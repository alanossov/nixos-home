{ lib, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/desktop.nix
    ./modules/firefox.nix
    ./modules/brave.nix
  ];

  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "brave";

  networking.hostName = "rpi5-1";
  networking.networkmanager.enable = true;
  # Wi-Fi (wld0). SSID/PSK kept out of git: root-only env file on the Pi, e.g.
  #   WIFI_SSID=…
  #   WIFI_PSK=…
  # Missing file → NetworkManager-ensure-profiles fails, wired unaffected.
  # Wired stays usable (NM prefers it while plugged in).
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ "/var/lib/nm-wifi.env" ];
    profiles.home-wifi = {
      connection = { id = "home-wifi"; type = "wifi"; autoconnect = true; };
      wifi = { mode = "infrastructure"; ssid = "$WIFI_SSID"; };
      wifi-security = { key-mgmt = "wpa-psk"; psk = "$WIFI_PSK"; };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
  time.timeZone = "Europe/Tallinn";
  boot.loader.raspberry-pi.bootloader = "kernel";   # README: recommended for new installs

  # hardware-configuration.nix is generated with --no-filesystems: the automounted
  # firmware partition comes out as autofs "systemd-1", or twice when mounted
  # (2026-12-09). Labels + options as the installer's sd-image module.
  fileSystems."/" = {
    device = "/dev/disk/by-label/NIXOS_SD";
    fsType = "ext4";
    options = [ "noatime" ];
  };
  fileSystems."/boot/firmware" = {
    device = "/dev/disk/by-label/FIRMWARE";
    fsType = "vfat";
    options = [ "noatime" "noauto" "x-systemd.automount" "x-systemd.idle-timeout=1min" ];
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "aleks" ];   # lets remote builds/copies from the laptop work
  };

  # aleks: sudo + SSH (key only). allan: sudo, local login only. root: no SSH.
  users.users.aleks = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" ];
    openssh.authorizedKeys.keys = [
      # personal/.ssh/id_ed25519 (SHA256:W8Bt…) — the intended key
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA4PvxBmfQ/fN+RLHK90Xkf04GeccWpfdzsykcL+0A9d aleks@laptop"
      # tplus/.ssh/id_ed25519 (SHA256:7094…): in the laptop's agent via impersonate/tplus/tplus.sh ssh-add; kept on request 2026-12-09
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDA/pUP6ShEQFxfGnKNTr4pIVhrJ4/oy7/uDo+CU5Li9 aleks@laptop"
    ];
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
  # Join once by hand: `sudo tailscale up` (prints login URL). State in /var/lib/tailscale.
  services.tailscale = { enable = true; openFirewall = true; };
  services.avahi ={ enable = true; nssmdns4 = true; publish = { enable = true; addresses = true; }; };  # ssh aleks@rpi5-1.local

  programs.nh = {
    enable = true;
    flake = "/home/aleks/nixos-home/rpi5-1";
    clean = { enable = true; extraArgs = "--keep 5 --keep-since 7d"; };   # SD space is small
  };

  environment.systemPackages = with pkgs; [ git vim htop fastfetch ];

  system.stateVersion = "26.05";   # install release; never bump
}

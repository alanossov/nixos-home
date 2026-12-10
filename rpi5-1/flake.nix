{
  description = "rpi5-1";

  nixConfig = {
    extra-substituters = [ "https://nixos-raspberrypi.cachix.org" ];
    extra-trusted-public-keys = [ "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI=" ];
  };

  inputs = {
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
    # Their exact nixpkgs rev → kernel always in their cache. ../docs/rpi5-install.md § nixpkgs pin.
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
            # raspberry-pi-5.page-size-16k: dropped 2026-12-09. Its jemalloc
            # overlay (pageSizeKiB 16) rebuilds gtk3/firefox/mdbook/… — 415 drvs,
            # not cached. Stock aarch64 jemalloc = 64 KiB pages, works on the 16K
            # kernel (upstream issue #64 predates that default).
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

{
  description = "Hyprland Profiles - Add HyDE like profiles to Hyprland";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
  };

  outputs = inputs @ {self, flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [
        inputs.home-manager.flakeModules.home-manager
      ];
      systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin"];
      perSystem = {
        config,
        self',
        inputs',
        pkgs,
        system,
        ...
      }: rec {
        packages.hyprland-profile-switcher = pkgs.callPackage ./packages/hyprland-profile-switcher {};
        packages.default = packages.hyprland-profile-switcher;
      };
      flake = {
        homeModules.default = import ./nix/homeManagerModules/hyprland-profile-switcher.nix self;
      };
    };
}

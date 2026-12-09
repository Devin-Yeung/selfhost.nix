{
  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1.*.tar.gz";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-utils.url = "github:numtide/flake-utils";
    nix-pnpm = {
      url = "github:pr0d1r2/nix-pnpm";
      flake = false;
    };
  };

  outputs = inputs@{ flake-parts, flake-utils, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = flake-utils.lib.defaultSystems;
      imports = [
        ./parts/packages.nix
        ./parts/nixos-modules.nix
        ./parts/checks.nix
      ];
    };
}

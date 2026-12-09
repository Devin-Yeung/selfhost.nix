{
  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1.*.tar.gz";
    nix-pnpm = {
      url = "github:pr0d1r2/nix-pnpm";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-pnpm,
    }:
    let
      # Smoke checks boot NixOS VMs, so they need KVM and run on x86_64-linux CI only.
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      smoke = pkgs.callPackage ./nix/smoke.nix { };
    in
    {
      overlays.default = import ./nix/overlays/pnpm-12.3.2.nix nix-pnpm;

      nixosModules.default = { lib, pkgs, ... }: {
        imports = [ ./modules ];
        services.self-host.afilmory.package = lib.mkDefault (
          (pkgs.extend self.overlays.default).callPackage ./nix/afilmory { }
        );
      };

      # One check per module, in nix/checks/. Register new ones here.
      checks.x86_64-linux = {
        smoke-observability = import ./nix/checks/observability.nix { inherit pkgs self smoke; };
      };
    };
}

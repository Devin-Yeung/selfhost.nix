{ inputs, ... }:
{
  perSystem = { pkgs, ... }:
    let
      pnpmOverlay = import ../nix/overlays/pnpm-12.3.2.nix inputs.nix-pnpm;
      pkgsWithPnpm = pkgs.extend pnpmOverlay;
    in
    {
      packages.afilmory = pkgsWithPnpm.callPackage ../pkgs/afilmory { };
    };
}

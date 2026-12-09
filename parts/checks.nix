{ self, ... }:
{
  perSystem = { pkgs, system, lib, ... }: {
    checks = lib.optionalAttrs (system == "x86_64-linux") {
      smoke-observability = import ../nix/checks/observability.nix {
        inherit pkgs self;
        smoke = pkgs.callPackage ../nix/smoke.nix { };
      };
    };
  };
}

{ self, ... }:
{
  flake.nixosModules = {
    afilmory = { lib, pkgs, ... }: {
      imports = [ ../modules/afilmory ];
      services.afilmory.package = lib.mkDefault self.packages.${pkgs.stdenv.hostPlatform.system}.afilmory;
    };
    observability = import ../modules/observability;
    default = { ... }: {
      imports = [ self.nixosModules.afilmory self.nixosModules.observability ];
    };
  };
}

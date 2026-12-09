{ self, ... }:
{
  perSystem =
    {
      pkgs,
      system,
      lib,
      ...
    }:
    {
      checks = lib.optionalAttrs (system == "x86_64-linux") {
        smoke-observability = import ../test/observability { inherit pkgs self; };
        smoke-afilmory = import ../test/afilmory { inherit pkgs self; };
      };
    };
}

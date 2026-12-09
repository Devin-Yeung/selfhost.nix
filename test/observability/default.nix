{ pkgs, self }:
pkgs.testers.runNixOSTest {
  name = "selfhost-smoke-observability";

  nodes.machine = {
    imports = [ self.nixosModules.observability ];
    services.observability.enable = true;
    environment.systemPackages = [ pkgs.jq ];
    virtualisation.memorySize = 2048;
  };

  testScript = builtins.readFile ./test.py;
}

{ pkgs, self }:
pkgs.testers.runNixOSTest {
  name = "selfhost-smoke-observability";

  nodes.machine = {
    imports = [ self.nixosModules.observability ];
    services.observability = {
      enable = true;
      grafana.secretKeyFile = "/etc/grafana-secret-key";
    };
    environment.etc."grafana-secret-key" = {
      text = "selfhost-smoke-test-grafana-secret-key";
      user = "grafana";
      group = "grafana";
      mode = "0400";
    };
    environment.systemPackages = [ pkgs.jq ];
    virtualisation.memorySize = 2048;
  };

  testScript = builtins.readFile ./test.py;
}

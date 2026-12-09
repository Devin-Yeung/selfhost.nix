{ pkgs, self }:
pkgs.testers.runNixOSTest {
  name = "selfhost-smoke-afilmory";

  nodes.machine = { lib, ... }: {
    imports = [ self.nixosModules.afilmory ];

    services.postgresql = {
      enable = true;
      ensureDatabases = [ "afilmory" ];
      ensureUsers = [ { name = "afilmory"; ensureDBOwnership = true; } ];
      authentication = lib.mkForce ''
        local all all trust
        host all all 127.0.0.1/32 trust
        host all all ::1/128 trust
      '';
    };
    services.redis.servers.afilmory = {
      enable = true;
      port = 6379;
    };
    services.afilmory = {
      enable = true;
      environmentFile = "/etc/afilmory-test.env";
    };
    environment.etc."afilmory-test.env".text = ''
      DATABASE_URL=postgresql://afilmory@127.0.0.1:5432/afilmory
      REDIS_URL=redis://127.0.0.1:6379/0
      CONFIG_ENCRYPTION_KEY=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
    '';
    systemd.services.afilmory.wantedBy = lib.mkForce [ ];
    environment.systemPackages = [ pkgs.jq ];
    virtualisation.memorySize = 2048;
  };

  testScript = /* python */ ''
    machine.wait_for_unit("postgresql.service")
    machine.wait_for_unit("redis-afilmory.service")
    machine.start_job("afilmory.service")
    machine.wait_for_unit("afilmory.service")
    machine.wait_until_succeeds(
        "curl -fsS http://127.0.0.1:1841/api/health | jq -e '.status == \"ok\"'", timeout=120
    )
  '';
}

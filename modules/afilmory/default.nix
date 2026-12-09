{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.self-host.afilmory;
in
{
  options.services.self-host.afilmory = {
    enable = lib.mkEnableOption "Afilmory";
    package = lib.mkPackageOption pkgs "afilmory" {
      default = null;
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 1841;
      description = "Local HTTP listening port.";
    };
    environmentFile = lib.mkOption {
      type = lib.types.str;
      description = ''
        Absolute path to a systemd environment file containing DATABASE_URL,
        REDIS_URL and CONFIG_ENCRYPTION_KEY. Keep the encryption key stable
        across restarts and restrict access to this file.
      '';
      example = "/run/secrets/afilmory.env";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.afilmory = {
      description = "Afilmory";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      environment = {
        NODE_ENV = "production";
        HOSTNAME = "127.0.0.1";
        PORT = toString cfg.port;
        EXIFTOOL_PATH = "${pkgs.exiftool}/bin/exiftool";
      };
      serviceConfig = {
        DynamicUser = true;
        StateDirectory = "afilmory";
        WorkingDirectory = cfg.package;
        EnvironmentFile = cfg.environmentFile;
        ExecStartPre = "${pkgs.nodejs_26}/bin/node ${cfg.package}/be/apps/core/dist/main.js db:migrate";
        ExecStart = "${pkgs.nodejs_26}/bin/node ${cfg.package}/be/apps/core/dist/main.js";
        Restart = "on-failure";
        NoNewPrivileges = true;
      };
    };
  };
}

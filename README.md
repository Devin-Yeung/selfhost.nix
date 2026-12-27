# selfhost.nix

Packages and NixOS modules for self-hosted services. Modules are off until you enable them.

## Usage

Add the flake and import the modules you need:

```nix
{
  inputs.selfhost.url = "github:Devin-Yeung/selfhost.nix";

  outputs = { nixpkgs, selfhost, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        selfhost.nixosModules.observability
        # selfhost.nixosModules.afilmory
        ./configuration.nix
      ];
    };
  };
}
```

Import `selfhost.nixosModules.default` instead to include all modules. The Afilmory package is also available independently as `selfhost.packages.${system}.afilmory`.

## Example: Afilmory

Afilmory requires an existing PostgreSQL database and Redis instance.
Provide their URLs and a persistent encryption key in a root-readable systemd environment file outside the Nix store:

```text
DATABASE_URL=postgresql://afilmory:password@localhost:5432/afilmory
REDIS_URL=redis://localhost:6379/0
CONFIG_ENCRYPTION_KEY=<64-character-hexadecimal-key>
```

Keep the encryption key stable across restarts and deployments.
Enable the service with:

```nix
{
  services.afilmory = {
    enable = true;
    environmentFile = "/run/secrets/afilmory.env";
  };
}
```

The service applies database migrations at startup and listens on `127.0.0.1:1841` by default.
Set `services.afilmory.port` to change the port.

## Example: observability

```nix
{
  services.observability = {
    enable = true;
    grafana = {
      secretKeyFile = "/run/secrets/grafana-secret-key";
      # To require login instead of anonymous admin access:
      # anonymousAdmin = false;
      # adminUser = "admin";
      # adminPasswordFile = "/run/secrets/grafana-admin-password";
    };
    dashboards = ./dashboards; # optional: a directory of Grafana dashboard JSON files
  };
}
```

Then:

- Send OTLP metrics, logs, and traces to the host on ports `4318` (HTTP) or `4317` (gRPC).
- Open Grafana at `http://<host>:3000`.

Ports are reachable only on the `tailscale0` interface by default.

## Checks

Each module has a NixOS VM smoke test under `test/<module>/`. Run them on an
x86_64 Linux machine with KVM:

```sh
nix build '.#checks.x86_64-linux.smoke-observability' --print-build-logs
nix build '.#checks.x86_64-linux.smoke-afilmory' --print-build-logs
```

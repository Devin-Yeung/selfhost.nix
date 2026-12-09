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

## Example: observability

Enable the stack (Grafana, VictoriaMetrics, VictoriaLogs, VictoriaTraces) in `configuration.nix`:

```nix
{
  services.observability = {
    enable = true;
    dashboards = ./dashboards; # optional: a directory of Grafana dashboard JSON files
  };
}
```

Then:

- Send OTLP metrics, logs, and traces to the host on ports `4318` (HTTP) or `4317` (gRPC).
- Open Grafana at `http://<host>:3000`.

Ports are reachable only on the `tailscale0` interface by default.

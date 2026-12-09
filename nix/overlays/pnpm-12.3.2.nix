pnpmSource: final: _prev:
let
  version = "12.3.2";
  assets = {
    aarch64-darwin = {
      name = "darwin-arm64";
      hash = "sha256-Fw9LBVq1QSKS1LNZWNJfT1kVyAGjdc4vVKwcOBAQXAQ=";
    };
    x86_64-darwin = {
      name = "darwin-x64";
      hash = "sha256-Lxf6E7B8A3kWbVTbPqPqQMc2x/AMwjYkC4Sz2zHjnjM=";
    };
    aarch64-linux = {
      name = "linux-arm64";
      hash = "sha256-SOxZc3Qa4EIH5eGlJTcm7y3hxSGd/OLliUCSysVlp0A=";
    };
    x86_64-linux = {
      name = "linux-x64";
      hash = "sha256-8zAPFLWdpU+iZV1TmawjegpdflH1FcMMueSok+2gFVU=";
    };
  };
  system = final.stdenv.hostPlatform.system;
  asset = assets.${system} or (throw "pnpm_12_3_2: unsupported system ${system}");
  upstream = final.callPackage (pnpmSource + "/pkgs/pnpm/package.nix") { };
in
{
  pnpm_12_3_2 = upstream.overrideAttrs (_: {
    inherit version;
    src = final.fetchurl {
      url = "https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-${asset.name}.tar.gz";
      inherit (asset) hash;
    };
  });
}

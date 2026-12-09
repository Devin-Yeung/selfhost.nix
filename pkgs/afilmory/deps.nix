{
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_12_3_2,
}:
let
  version = "unstable-2026-11-18";
  src = fetchFromGitHub {
    owner = "Afilmory";
    repo = "afilmory";
    rev = "b013458f2232ee3dbfddc66f1f3cc2aa92b1fa85";
    hash = "sha256-J5nYHFJwv9YMcVEdwZBg5Z2nh051fwVs8QRQCzg2g48=";
  };
in
fetchPnpmDeps {
  pname = "afilmory";
  inherit version src;
  pnpm = pnpm_12_3_2;
  pnpmWorkspaces = [
    "@afilmory/core..."
    "@afilmory/web..."
    "@afilmory/dashboard..."
  ];
  fetcherVersion = 5;
  prePnpmInstall = ''
    export pnpm_config_network_concurrency=4
  '';
  hash = "sha256-IV/bDbcdRr/XmC7Bli6IhaPolkCTe2uk4MZdJIy/cvY=";
}

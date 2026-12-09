{
  stdenv,
  nodejs_26,
  pnpm_12_3_2,
  pnpmConfigHook,
  callPackage,
}:
let
  pnpmDeps = callPackage ./deps.nix { };
in
stdenv.mkDerivation {
  pname = "afilmory-build";
  inherit (pnpmDeps) version src;
  inherit pnpmDeps;

  nativeBuildInputs = [
    nodejs_26
    pnpm_12_3_2
    pnpmConfigHook
  ];

  postPatch = ''
    cp config.example.json config.json
    cp builder.config.default.ts builder.config.ts
  '';

  pnpmWorkspaces = [
    "@afilmory/core..."
    "@afilmory/web..."
    "@afilmory/dashboard..."
  ];

  buildPhase = ''
    runHook preBuild
    # The isolated Nix sandbox makes SWC's cache ancestor checks unnecessarily strict.
    export SWC_NATIVE_BINDING_CACHE_SKIP_SECURITY_CHECK=1
    pnpm --filter @afilmory/web build:serve
    pnpm --filter @afilmory/dashboard build
    pnpm --filter @afilmory/core build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    mkdir -p "$out/be/apps/core" "$out/be/packages/db"
    cp -r node_modules "$out/node_modules"
    cp -r be/apps/core/node_modules "$out/be/apps/core/node_modules"
    cp -r be/apps/core/dist "$out/be/apps/core/dist"
    mkdir -p "$out/be/apps/core/dist/static"
    cp -r apps/web/dist "$out/be/apps/core/dist/static/web"
    cp -r be/apps/dashboard/dist "$out/be/apps/core/dist/static/dashboard"
    mkdir -p "$out/dist"
    ln -s ../be/apps/core/dist/static "$out/dist/static"
    cp -r be/packages/db/migrations "$out/migrations"
    find "$out" -xtype l -delete
    for dependency in ioredis; do
      ln -sfn "../../../../node_modules/.pnpm/node_modules/$dependency" "$out/be/apps/core/node_modules/$dependency"
    done
    ln -sfn ../../../../node_modules/sharp "$out/be/apps/core/node_modules/sharp"
    runHook postInstall
  '';
}

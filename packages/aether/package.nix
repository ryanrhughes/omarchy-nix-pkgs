# Aether — native Omarchy theming app.
#
# A Wails v2 application: a Go backend (github.com/wailsapp/wails/v2) with an
# embedded Svelte/Vite frontend. main.go does `//go:embed all:frontend/dist`,
# so the frontend must be built to frontend/dist before `go build`. The same
# binary also exposes a headless CLI (flags like `--status`, `--apply`) and an
# IPC subcommand mode for the running GUI instance.
#
# Build strategy (mirrors `wails build` without requiring the wails CLI):
#   1. `frontend` — a stdenvNoCC derivation compiles the Svelte/Vite app to a
#      dist tree. npm deps are prefetched as a FOD (fetchNpmDeps). We use
#      `npm install` (not `npm ci`) because the upstream package-lock.json
#      omits the @emnapi/* optional peer deps of @napi-rs/wasm-runtime (pulled
#      by the wasm32-wasi fallbacks of @tailwindcss/oxide and @rolldown/binding),
#      which `npm ci` rejects as out of sync. `npm install --offline` resolves
#      them from the prefetched cache and patches the lockfile in place.
#   2. buildGoModule compiles the Go binary against WebKitGTK 4.1 (the
#      `webkit2_41` wails build tag). postPatch drops the prebuilt dist into
#      frontend/dist so //go:embed resolves. (postPatch also runs in the
#      go-modules FOD harmlessly — `go mod vendor` ignores frontend/dist.)
#
{
  lib,
  stdenvNoCC,
  buildGoModule,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs_22,
  pkg-config,
  wrapGAppsHook3,
  webkitgtk_4_1,
  gtk3,
  glib,
  nix-update-script,
}:

let
  version = "4.33.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "aether";
    tag = "v${version}";
    hash = "sha256-L72Zlxjer5b52+QCIoE5GSRadBEeBFFXw4estcHDZaQ=";
  };

  # fetcherVersion 2 fetches packuments, which npm install needs to resolve
  # the lockfile-missing @emnapi/* optional deps offline.
  npmDeps = fetchNpmDeps {
    inherit src;
    sourceRoot = "${src.name}/frontend";
    hash = "sha256-zj1BbI+8DxpaNDIfdXfK03XjtNoJS0Po1QEJ0ZHxoj8=";
    fetcherVersion = 2;
  };

  # Svelte/Vite frontend -> frontend/dist (consumed via //go:embed).
  frontend = stdenvNoCC.mkDerivation {
    pname = "aether-frontend";
    inherit version src npmDeps;
    sourceRoot = "${src.name}/frontend";

    nativeBuildInputs = [ nodejs_22 ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      export npm_config_cache="$PWD/npm-cache"
      cp -r "${npmDeps}"/. "$npm_config_cache"/
      chmod -R u+w "$npm_config_cache"
      npm install --offline --no-audit --no-fund --no-progress
      # npm-installed bin shims (and their symlink targets, e.g.
      # vite/bin/vite.js) use `#!/usr/bin/env node`, which does not exist in
      # the Nix sandbox. Rewrite the whole node_modules tree (matches
      # buildNpmPackage's npmConfigHook).
      patchShebangs node_modules
      npm run build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir "$out"
      cp -r dist/. "$out"/
      runHook postInstall
    '';
  };
in
buildGoModule (_finalAttrs: {
  pname = "aether";
  inherit version src;

  vendorHash = "sha256-i8Tr4zKm+LaaZ/zKA8yoZC5mv2s4DUqaeT7Iq0uB+ME=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    glib
  ];

  # Wails v2 production desktop build. `production` selects the real app
  # runtime (without it wails ships a stub that errors "will not build without
  # the correct build tags"); `webkit2_41` links against WebKitGTK 4.1 (the
  # upstream Makefile picks this when webkit2gtk-4.0 is absent — our case).
  tags = [
    "production"
    "webkit2_41"
  ];

  # Use the upstream package-manager guard for both the GUI and the CLI.
  ldflags = [
    "-X aether/cli.Version=${version}"
    "-X aether/internal/update.packageUpdateCommand=Nix"
  ];

  postPatch = ''
    rm -rf frontend/dist
    cp -r ${frontend} frontend/dist
    substituteInPlace internal/update/managed.go \
      --replace-fail 'aether is managed by your package manager. To update it, run: %s' \
        'Aether is managed by %s. Update your profile or system configuration.'
  '';

  # GUI app — tests need a display/running instance; not meaningful sandboxed.
  doCheck = false;

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/aether/LICENSE"
    install -Dm644 build/linux/aether.desktop \
      "$out/share/applications/aether.desktop"
    install -Dm644 assets/aether-icon-512.png \
      "$out/share/icons/hicolor/512x512/apps/aether.png"
  '';

  passthru = {
    inherit frontend;
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "frontend"
      ];
    };
  };

  meta = {
    description = "Generate Omarchy themes from wallpaper colors";
    homepage = "https://github.com/omacom/aether";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "aether";
  };
})

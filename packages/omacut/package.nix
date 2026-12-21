{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  ffmpeg,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omacut";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omacut";
    rev = "v${finalAttrs.version}";
    hash = "sha256-g6xtaj6XSkP4B49H6McLQXV2pK9y0i2MwSF8R341mxw=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
  ];

  enableParallelBuilding = true;

  qtWrapperArgs = [
    "--prefix PATH : ${lib.makeBinPath [ ffmpeg ]}"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm644 LICENSE "$out/share/licenses/omacut/LICENSE"
    install -Dm555 omacut "$out/bin/omacut"
    install -Dm644 pkgbuild/omacut.svg \
      "$out/share/icons/hicolor/scalable/apps/omacut.svg"
    install -Dm644 pkgbuild/omacut.desktop \
      "$out/share/applications/omacut.desktop"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Trim and export video clips";
    homepage = "https://github.com/omacom/omacut";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "omacut";
  };
})

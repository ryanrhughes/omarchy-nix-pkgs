{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  ffmpeg,
  zlib,
  libwebp,
  source-highlight,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hype";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "hype";
    rev = "v${finalAttrs.version}";
    hash = "sha256-GOhNOPuOf4eXcXUZfylJYccUW7vsifAahqOIBzytZ48=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtimageformats
    qt6.qtsvg
    zlib
    libwebp
  ];

  enableParallelBuilding = true;

  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        ffmpeg
        source-highlight
      ]
    }"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm555 hype "$out/bin/hype"
    install -Dm644 LICENSE "$out/share/licenses/hype/LICENSE"
    install -Dm644 pkgbuild/hype.svg \
      "$out/share/icons/hicolor/scalable/apps/hype.svg"
    install -Dm644 pkgbuild/hype.desktop \
      "$out/share/applications/hype.desktop"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Markdown presentations with a visual slide editor";
    homepage = "https://github.com/omacom/hype";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "hype";
  };
})

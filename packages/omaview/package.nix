{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  wl-clipboard,
  wayland,
  wayland-protocols,
  wayland-scanner,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omaview";
  version = "0.1.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omaview";
    rev = "v${finalAttrs.version}";
    hash = "sha256-+ZuJPfMCNDM2UT1+fXPCu9IAw3pn0HLzTJVa5MQ2SNs=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    ffmpeg
    wayland
    wayland-protocols
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Probing and frame extraction call the FFmpeg tools by name.
  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        ffmpeg
        wl-clipboard
      ]
    }"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 omaview "$out/bin/omaview"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/omaview/LICENSE"
    install -Dm644 "$src/share/omaview.svg" "$out/share/icons/hicolor/scalable/apps/omaview.svg"
    install -Dm644 "$src/share/omaview.desktop" "$out/share/applications/omaview.desktop"
    install -Dm644 "$src/README.md" "$out/share/doc/omaview/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Omarchy's picture viewer and media player";
    homepage = "https://github.com/omacom/omaview";
    license = lib.licenses.mit;
    mainProgram = "omaview";
    platforms = lib.platforms.linux;
  };
})

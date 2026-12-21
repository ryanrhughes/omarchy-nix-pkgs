{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  glib,
  libarchive,
  xdg-terminal-exec,
  poppler-utils,
  wayland,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "folio";
  version = "0.8.6";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "folio";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4mhmc4+evZ8I6y4k4/PfAMejif2xDX4CymHdVlOWscc=";
  };

  cmakeFlags = [ "-DBUILD_TESTING=OFF" ];

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    glib
    wayland
    qt6.qtwebengine # QtQuick.Pdf previews
    zlib
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Archive operations, terminal launch and PDF thumbnails run external tools.
  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        libarchive
        xdg-terminal-exec
        poppler-utils
      ]
    }"
  ];

  meta = {
    description = "Files: Omarchy's file manager, quiet, keyboard-first and following the theme";
    homepage = "https://github.com/omacom/folio";
    license = lib.licenses.mit;
    mainProgram = "folio";
    platforms = lib.platforms.linux;
  };
})

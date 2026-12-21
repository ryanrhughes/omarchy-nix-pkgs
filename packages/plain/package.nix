{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "plain";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "plain";
    rev = "v${finalAttrs.version}";
    hash = "sha256-q6CgaS0pO2Hx7jcET9+cePSpaemlzD8c89wQekZfqno=";
  };

  nativeBuildInputs = [
    cmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 plain "$out/bin/plain"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/plain/LICENSE"
    install -Dm644 "$src/pkgbuild/plain.svg" "$out/share/icons/hicolor/scalable/apps/plain.svg"
    install -Dm644 "$src/pkgbuild/plain.desktop" "$out/share/applications/plain.desktop"
    install -Dm644 "$src/README.md" "$out/share/doc/plain/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Omarchy's text editor for config files";
    homepage = "https://github.com/omacom/plain";
    license = lib.licenses.mit;
    mainProgram = "plain";
    platforms = lib.platforms.linux;
  };
})

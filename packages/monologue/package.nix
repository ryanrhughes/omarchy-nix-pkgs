{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  qt6,
  ffmpeg,
  libpulseaudio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "monologue";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "monologue";
    rev = "v${finalAttrs.version}";
    hash = "sha256-juzlFfzZ9ZtCKwy8/ckJAOhgN+4NwZ3QyN4Fzr8Vvqs=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    pkg-config # common.pri: CONFIG += link_pkgconfig, PKGCONFIG += libpulse
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    libpulseaudio
  ];

  # QIcon takes a Qt resource path. A qrc URL is treated as a local file name.
  postPatch = ''
    substituteInPlace src/main.cpp --replace-fail 'QIcon("qrc:/monologue.svg")' 'QIcon(":/monologue.svg")'
  '';

  enableParallelBuilding = true;

  qtWrapperArgs = [
    "--prefix PATH : ${lib.makeBinPath [ ffmpeg ]}"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm555 monologue "$out/bin/monologue"
    install -Dm644 LICENSE "$out/share/licenses/monologue/LICENSE"
    install -Dm644 pkgbuild/monologue.svg \
      "$out/share/icons/hicolor/scalable/apps/monologue.svg"
    install -Dm644 pkgbuild/monologue.desktop \
      "$out/share/applications/monologue.desktop"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Record and trim webcam video";
    homepage = "https://github.com/omacom/monologue";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "monologue";
  };
})

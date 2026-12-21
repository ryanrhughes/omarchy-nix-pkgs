# flowtunes — Endless music in the genre you pick, made with Omarchy local
# music models (omacom/flowtunes, MIT). Qt6 Quick + CMake + qtshadertools.
{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  bash,
  makeFontsConf,
  dejavu_fonts,
  dbus,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flowtunes";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "flowtunes";
    rev = "v${finalAttrs.version}";
    hash = "sha256-x9Hv7vNwqJFEcdngw72Snf2qmYp34nyi7HDvhCB7VPs=";
  };

  env.LC_ALL = "C.UTF-8";

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.qtshadertools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Generate previews and waveforms even outside an Omarchy session.
  qtWrapperArgs = [ "--prefix PATH : ${lib.makeBinPath [ ffmpeg ]}" ];

  postPatch = ''
    substituteInPlace tests/flowtunes_tests.cpp \
      --replace-fail '/bin/bash' '${bash}/bin/bash' \
      --replace-fail '/bin/sh' '${bash}/bin/sh'
  '';

  doCheck = true;
  nativeCheckInputs = [ ffmpeg ];
  checkPhase = ''
    runHook preCheck
    export HOME="$TMPDIR/home" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
    export QML_IMPORT_PATH="${qt6.qtdeclarative}/${qt6.qtbase.qtQmlPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtQmlPrefix}"
    export QT_PLUGIN_PATH="${qt6.qtsvg}/${qt6.qtbase.qtPluginPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtPluginPrefix}"
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    mkdir -p "$HOME"
    ${dbus}/bin/dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf -- ./flowtunes_tests
    runHook postCheck
  '';

  meta = {
    description = "Endless music in the genre you pick, made with Omarchy local music models";
    homepage = "https://github.com/omacom/flowtunes";
    license = lib.licenses.mit;
    mainProgram = "flowtunes";
    platforms = lib.platforms.linux;
  };
})

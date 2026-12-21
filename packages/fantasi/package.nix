# fantasi — Make and change images with Omarchy local image models
# (omacom/fantasi, MIT). Qt6 Quick + CMake + qtshadertools + FFmpeg.
{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  bash,
  coreutils,
  makeFontsConf,
  dejavu_fonts,
  dbus,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fantasi";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "fantasi";
    rev = "v${finalAttrs.version}";
    hash = "sha256-iF5Or+Ug8D0sEVa8H39ebgMyuMN5J8t6Apnhw0A1Gnk=";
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
    substituteInPlace tests/fantasi_tests.cpp \
      --replace-fail '/bin/bash' '${bash}/bin/bash' \
      --replace-fail '/bin/sh' '${bash}/bin/sh' \
      --replace-fail '/bin/true' '${coreutils}/bin/true' \
      --replace-fail '/bin/false' '${coreutils}/bin/false'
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
    ${dbus}/bin/dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf -- ./fantasi_tests
    runHook postCheck
  '';

  meta = {
    description = "Make and change images with Omarchy local image models";
    homepage = "https://github.com/omacom/fantasi";
    license = lib.licenses.mit;
    mainProgram = "fantasi";
    platforms = lib.platforms.linux;
  };
})

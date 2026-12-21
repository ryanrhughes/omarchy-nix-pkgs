# Both model clients support offscreen capture without a running model.
{
  runCommand,
  makeFontsConf,
  dejavu_fonts,
  desktop-file-utils,
  ffmpeg,
  package,
  smokeTest,
}:

runCommand "${package.pname}-smoke-test"
  {
    nativeBuildInputs = [
      package
      desktop-file-utils
    ];
    FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
    LC_ALL = "C.UTF-8";
  }
  ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${package}/share/applications/${package.pname}.desktop
    export OMARCHY_LOOK_SCREENSHOT="$PWD/window.png" OMARCHY_LOOK_SIZE=960x700
    ${smokeTest}
    ${ffmpeg.bin}/bin/ffprobe -v error -show_entries stream=codec_name,width,height \
      -of csv=p=0 window.png | grep -Fx 'png,960,700'
    touch "$out"
  ''

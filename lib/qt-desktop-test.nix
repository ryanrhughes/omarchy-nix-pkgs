{
  runCommand,
  dbus,
  desktop-file-utils,
  glib,
  makeFontsConf,
  dejavu_fonts,
  xclip,
  xdotool,
  xvfb-run,
}:

package: test:
runCommand "${package.pname}-smoke-test"
  {
    nativeBuildInputs = [
      package
      dbus
      desktop-file-utils
      glib
      xclip
      xdotool
      xvfb-run
    ];
    FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
    LC_ALL = "C.UTF-8";
  }
  ''
    export desktop=${package}/share/applications/${package.pname}.desktop
    desktop-file-validate "$desktop"
    test -s ${package}/share/icons/hicolor/scalable/apps/${package.pname}.svg
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=software
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    cd "$HOME"
    xvfb-run -a dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf -- timeout 30 bash -eu <<'TEST'
    launch() {
      local title=$1
      shift
      gio launch "$desktop" "$@"
      window=$(xdotool search --sync --onlyvisible --name "$title")
      xdotool windowfocus --sync "$window"
      app=$(xdotool getwindowpid "$window")
      trap 'kill "$app"' EXIT
    }
    ${test}
    TEST
    touch "$out"
  ''

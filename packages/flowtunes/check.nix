{
  callPackage,
  flowtunes,
  dbus,
  glib,
}:
callPackage ../../lib/model-app-test.nix {
  package = flowtunes;
  smokeTest = ''
    timeout 20 ${dbus}/bin/dbus-run-session --dbus-daemon=${dbus}/bin/dbus-daemon \
      --config-file=${dbus}/share/dbus-1/session.conf -- bash -eu <<'TEST'
    flowtunes &
    pid=$!
    name=org.mpris.MediaPlayer2.flowtunes
    ${glib.bin}/bin/gdbus wait --session --timeout 10 "$name"
    ${glib.bin}/bin/gdbus call --session --dest "$name" --object-path /org/mpris/MediaPlayer2 \
      --method org.freedesktop.DBus.Properties.Get org.mpris.MediaPlayer2.Player PlaybackStatus | grep -F Stopped
    wait "$pid"
    TEST
  '';
}

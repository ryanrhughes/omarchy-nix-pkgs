{
  callPackage,
  omacut,
  ffmpeg,
  xdotool,
  xvfb-run,
}:

callPackage ../../lib/media-test.nix {
  package = omacut;
  tools = [
    xdotool
    xvfb-run
  ];
  smokeTest = ''
    ${ffmpeg}/bin/ffmpeg -v error -f lavfi -i color=blue:size=320x180 -t 1 clip.mp4
    # The file name only appears in the title once ffprobe has read the duration.
    QT_QPA_PLATFORM=xcb xvfb-run -a timeout 20 bash -eu <<'TEST'
    ${omacut}/bin/omacut "$PWD/clip.mp4" &
    pid=$!
    window=$(xdotool search --sync --onlyvisible --name '^omacut .*clip[.]mp4$')
    xdotool windowfocus --sync "$window" key q
    wait "$pid"
    TEST
  '';
}

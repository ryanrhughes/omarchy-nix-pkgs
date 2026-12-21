{ callPackage, omacalc }:
let
  desktopTest = callPackage ../../lib/qt-desktop-test.nix { };
in
desktopTest omacalc ''
  test -s ${omacalc}/share/licenses/omacalc/OFL.txt
  launch '^Omacalc$'
  xdotool type '42*3+7'
  xdotool key Return ctrl+c
  until [ "$(xclip -selection clipboard -o 2>/dev/null)" = 133 ]; do sleep 0.1; done
''

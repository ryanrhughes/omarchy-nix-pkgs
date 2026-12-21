{ callPackage, folio }:
let
  desktopTest = callPackage ../../lib/qt-desktop-test.nix { };
in
desktopTest folio ''
  desktop-file-validate ${folio}/share/applications/folio-chooser.desktop
  mkdir Documents
  touch Documents/notes.txt
  launch '^Documents$' "$PWD/Documents"
  # The file pane starts accepting input once the compositor settles.
  until [ "$(xclip -selection clipboard -o 2>/dev/null)" = "$PWD/Documents/notes.txt" ]; do
    xdotool key ctrl+a ctrl+shift+c
    sleep 0.1
  done
''

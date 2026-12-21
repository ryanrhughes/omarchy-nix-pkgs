{ callPackage, plain }:
let
  desktopTest = callPackage ../../lib/qt-desktop-test.nix { };
in
desktopTest plain ''
  printf 'enabled = false\n' > settings.toml
  ln -s settings.toml config.toml
  launch 'config[.]toml' "$PWD/config.toml"
  xdotool key ctrl+a
  xdotool type 'enabled = true'
  xdotool key ctrl+s
  until grep -Fxq 'enabled = true' settings.toml; do sleep 0.1; done
  test -L config.toml
''

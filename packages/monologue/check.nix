{ callPackage, monologue }:

callPackage ../../lib/media-test.nix {
  package = monologue;
  smokeTest = ''
    timeout 20 ${monologue}/bin/monologue --smoke-test
  '';
}

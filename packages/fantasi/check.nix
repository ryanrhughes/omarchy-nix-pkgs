{ callPackage, fantasi }:
callPackage ../../lib/model-app-test.nix {
  package = fantasi;
  smokeTest = ''
    if fantasi generate "mountain lake" >result 2>&1; then exit 1; fi
    grep -F 'no image model is running' result
    timeout 20 fantasi open "mountain lake"
  '';
}

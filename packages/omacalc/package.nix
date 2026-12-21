{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omacalc";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omacalc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-I+WxkMz/2hCf4OpJKu99+30c0CxyxFD0M6eSLFDLs1I=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
  ];

  enableParallelBuilding = true;

  # v0.2.2 lacks desktop assets. Keep the launcher, icon and MIT notice from
  # omacom/omarchy-pkgs@b73a15f4ece33e0508034c8570146a4a56cd481d alongside this recipe.
  installPhase = ''
    runHook preInstall
    install -Dm555 omacalc "$out/bin/omacalc"
    install -Dm644 ${./omacalc.desktop} "$out/share/applications/omacalc.desktop"
    install -Dm644 ${./omacalc.svg} "$out/share/icons/hicolor/scalable/apps/omacalc.svg"
    install -Dm644 LICENSE fonts/OFL.txt -t "$out/share/licenses/omacalc"
    install -Dm644 ${./LICENSE.assets} "$out/share/licenses/omacalc/LICENSE.assets"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple calculator (Omarchy app)";
    homepage = "https://github.com/omacom/omacalc";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omacalc";
  };
})

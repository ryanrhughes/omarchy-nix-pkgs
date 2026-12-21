{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  qt6,
  poppler,
  qpdf,
  nss,
  nssTools,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "signed";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "signed";
    rev = "v${finalAttrs.version}";
    hash = "sha256-fH5jXdO0uNsRblramzU0lcP3Dvv7pMZjf41FdE3lKjY=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    pkg-config
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    # Match Poppler's Qt bindings to the Qt used by Signed.
    (poppler.override {
      qt6Support = true;
      inherit (qt6) qtbase;
    })
    qpdf
    nss
  ];

  enableParallelBuilding = true;

  # The certificate dialog invokes certutil and pk12util.
  qtWrapperArgs = [ "--prefix PATH : ${lib.makeBinPath [ nssTools ]}" ];

  installPhase = ''
    runHook preInstall
    install -Dm555 signed "$out/bin/signed"
    install -Dm644 pkgbuild/signed.svg \
      "$out/share/icons/hicolor/scalable/apps/signed.svg"
    install -Dm644 pkgbuild/signed.desktop \
      "$out/share/applications/signed.desktop"
    install -Dm644 LICENSE -t "$out/share/licenses/signed"
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sign PDFs and fill them in with text and dates (Omarchy app)";
    homepage = "https://github.com/omacom/signed";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "signed";
  };
})

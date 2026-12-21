{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  qt6,
  kdePackages,
  wayland,
  wayland-scanner,
  wayland-protocols,
  libdeflate,
  wl-clipboard,
  tesseract,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omasnap";
  version = "1.26.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omasnap";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4mNe+ZOaBV/nrSd9Wos+eBR+vb/1HQOrD5J2mlJ2uck=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    # find_program(WAYLAND_SCANNER) in CMakeLists.txt.
    wayland-scanner
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    # LayerShellQt::Interface (Qt6 flavor lives under kdePackages).
    kdePackages.layer-shell-qt
    # pkg_check_modules wayland-client.
    wayland
    # ext-foreign-toplevel-list / ext-image-capture-source /
    # ext-image-copy-capture XMLs (patched in below).
    wayland-protocols
    libdeflate
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "/usr/share/wayland-protocols" "${wayland-protocols}/share/wayland-protocols"
  '';

  cmakeFlags = [
    "-DOMASNAP_VERSION=${finalAttrs.version}"
    "-DCMAKE_BUILD_TYPE=Release"
  ];

  # The running Hyprland session supplies its matching hyprctl.
  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        wl-clipboard
        tesseract
      ]
    }"
  ];

  postInstall = ''
    install -Dm644 "${finalAttrs.src}/README.md" "$out/share/doc/omasnap/README.md"
    install -Dm644 "${finalAttrs.src}/LICENSE" "$out/share/licenses/omasnap/LICENSE"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Capture and annotate screenshots on Hyprland";
    homepage = "https://github.com/omacom/omasnap";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
      lib.licenses.isc
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omasnap";
  };
})

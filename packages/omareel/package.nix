{
  lib,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  cmake,
  corrosion,
  ninja,
  pkg-config,
  rustc,
  qt6,
  kdePackages,
  hyprland,
  ffmpeg,
  libdrm,
  libevdev,
  libgbm,
  libjpeg_turbo,
  libva,
  libxkbcommon,
  wayland,
  fontconfig,
  gifsicle,
  gpu-screen-recorder,
  pulseaudio,
  slurp,
  xdg-utils,
}:

let
  # CXX-Qt queries a single qmake prefix for all Qt headers and .prl files.
  qtSdk = qt6.env "omareel-qt-sdk" [
    qt6.qtdeclarative
    qt6.qtmultimedia
  ];
in
hyprland.stdenv.mkDerivation (finalAttrs: {
  pname = "omareel";
  version = "0.5.0-unstable-2026-11-27";

  # Includes fixes for black video exports and portal file dialogs after v0.5.0.
  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omareel";
    rev = "006ce2d3c4705e9f5f141d7a49b47f9d9f77ba2e";
    hash = "sha256-1QFYxkFyiMrSP2pephZL9W9QCCMIoAL0VCTne67zmoM=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-7YKFiedw61xoAB2ffC/55CO+4JldjpJbOhWb5rOaS+w=";
  };

  nativeBuildInputs = [
    cargo
    cmake
    corrosion
    ninja
    pkg-config
    qt6.qtshadertools
    qt6.wrapQtAppsHook
    rustPlatform.cargoSetupHook
    rustc
  ];

  buildInputs = [
    ffmpeg
    kdePackages.layer-shell-qt
    libdrm
    libevdev
    libgbm
    libjpeg_turbo
    libva
    libxkbcommon
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtimageformats
    qt6.qtsvg
    qt6.qtwayland
    wayland
    hyprland
  ]
  ++ hyprland.buildInputs;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" false)
    (lib.cmakeFeature "OMAREEL_HYPRLAND_HEADERS" "${lib.getDev hyprland}/include/hyprland")
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'cxx_qt_import_crate(MANIFEST_PATH' 'cxx_qt_import_crate(QMAKE ${qtSdk}/bin/qmake MANIFEST_PATH'

    # The editor opens the FFmpeg libraries lazily with dlopen.
    substituteInPlace crates/omareel_core/csrc/ffmpeg_dl.c \
      --replace-fail '{"lib' '{"${lib.getLib ffmpeg}/lib/lib'
    substituteInPlace crates/omareel_core/src/omarchy_paths.rs \
      --replace-fail /usr/share/omarchy/themes /run/current-system/sw/share/omarchy/themes
  '';

  postInstall = ''
    install -Dm644 "$src/pkg/icons/omareel-512.png" "$out/share/icons/hicolor/512x512/apps/omareel.png"
    install -Dm644 -t "$out/share/licenses/omareel" "$src/LICENSE" "$src"/LICENSES/*.txt
    test -s "$out/lib/omareel/omareel-capture-exclude.so"
    test -s "$out/lib/omareel/omareel-capture-exclude.so.hash"
  '';

  preFixup = ''
    qtWrapperArgs+=(
      --set-default OMAREEL_PLUGIN_PATH "$out/lib/omareel/omareel-capture-exclude.so"
      --prefix PATH : "${
        lib.makeBinPath [
          ffmpeg
          fontconfig.bin
          gifsicle
          slurp
          pulseaudio
          xdg-utils
        ]
      }"
      --suffix PATH : "${
        lib.makeBinPath [
          gpu-screen-recorder
          hyprland
        ]
      }"
    )
  '';

  meta = {
    description = "Screen recorder and editor for Omarchy and Hyprland";
    homepage = "https://github.com/omacom/omareel";
    license = lib.licenses.mit;
    mainProgram = "omareel";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})

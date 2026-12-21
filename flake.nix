{
  description = "Independent Nix packages for the Omarchy desktop";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      packagesFor =
        pkgs:
        lib.filterAttrs (_: pkg: lib.meta.availableOn pkgs.stdenv.hostPlatform pkg) (
          lib.packagesFromDirectoryRecursive {
            inherit (pkgs) callPackage;
            directory = ./packages;
          }
        );

      packages = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system: packagesFor nixpkgs.legacyPackages.${system}
      );
    in
    {
      inherit packages;
      checks = lib.mapAttrs (
        system: apps:
        apps
        // lib.mapAttrs' (
          name: package:
          lib.nameValuePair "${name}-smoke" (
            nixpkgs.legacyPackages.${system}.callPackage (./packages + "/${name}/check.nix") {
              ${name} = package;
            }
          )
        ) apps
      ) packages;
      overlays.default = final: _: { omarchyPkgs = packagesFor final; };
    };
}

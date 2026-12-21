{
  description = "Independent Nix packages for the Omarchy desktop";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      packagesFor =
        pkgs:
        let
          recipes = lib.packagesFromDirectoryRecursive {
            inherit (pkgs) callPackage;
            directory = ./packages;
          };
        in
        lib.filterAttrs (_: pkg: lib.meta.availableOn pkgs.stdenv.hostPlatform pkg) (
          recipes
          // {
            # Preserve buildLinux.override for NixOS boot.kernelPatches.
            # callPackage would replace it with the recipe's { pkgs } arguments.
            linux-omarchy = import ./packages/linux-omarchy/package.nix { inherit pkgs; };
          }
        );

      packages = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system: packagesFor nixpkgs.legacyPackages.${system}
      );
    in
    {
      inherit packages;
      apps.x86_64-linux.fetch-kernel = {
        type = "app";
        program = "${self}/kernel-cache/fetch";
        meta.description = "Download the signed Omarchy kernel, modules and headers without compiling";
      };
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

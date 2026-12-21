# Omarchy Nix packages

An independent collection of Nix packages for [Omarchy NixOS](https://github.com/ryanrhughes/omarchy-nixos).
It includes [Omawrite](https://github.com/omacom/omawrite), a Markdown editor, and
[Omareel](https://github.com/omacom/omareel), a screen recorder and editor for Hyprland.

## Use the collection

Cinque registers `omarchy-pkgs` with a pinned revision. On another system, register it once per user.

```sh
nix registry add omarchy-pkgs github:ryanrhughes/omarchy-nix-pkgs
```

## Write with Omawrite

Cinque includes Omawrite by default. Open a Markdown file with `omawrite notes.md`.
To run it directly from the registry on another system, use `nix run omarchy-pkgs#omawrite -- notes.md`.
For a persistent installation, use `nix profile add omarchy-pkgs#omawrite`.

The [recipe](packages/omawrite/package.nix) bundles IBM Plex Mono and its SIL Open Font License.
The [smoke test](packages/omawrite/check.nix) opens a Markdown file through the desktop launcher,
saves an edit and verifies the printed text and font in a PDF.

## Install Omareel

Open **Install → Package** and search for `omareel`, or install it as a personal app from the terminal.

```sh
omarchy pkg add --profile omarchy-pkgs#omareel
omareel
```

The first installation can take a few minutes while Nix compiles Omareel. No NixOS rebuild is needed.
If the picker is already open, reopen it. To force a fresh lookup, run
`omarchy pkg search --refresh omarchy-pkgs#omareel`.

Omarchy saves the package name in `~/.config/omarchy/apps.json`. Register the same alias on a new machine
before restoring that file. Use `omarchy update apps` to update personal apps and
`omarchy pkg drop --profile omarchy-pkgs#omareel` to remove Omareel.

With plain Nix, try it once with `nix run github:ryanrhughes/omarchy-nix-pkgs#omareel`.
For a persistent install outside Omarchy, use `nix profile add github:ryanrhughes/omarchy-nix-pkgs#omareel`.

## Recording on Hyprland

The package includes the capture exclusion plugin. Omareel checks the running Hyprland commit before loading it.
If the versions differ, the recording controls move outside the captured area.
Click and shortcut effects require access to input devices. See the [upstream guide](https://github.com/omacom/omareel/blob/master/docs/USAGE.md)
for recording options.

The [recipe](packages/omareel/package.nix) pins an upstream commit after v0.5.0 with fixes for black video exports
and file dialogs. The application still reports 0.5.0.

## Add a package

Create `packages/<name>/package.nix` as a function that accepts Nixpkgs dependencies and returns a derivation.
Include `meta.description`, `meta.mainProgram` and `meta.platforms`. The flake discovers each directory automatically.
For example, to test a new package named `example` from this checkout, run

```sh
git add packages/example
nix build .#example
nix flake check
```

The flake exports `packages` for x86_64-linux and aarch64-linux. The default overlay exposes
`pkgs.omarchyPkgs.omareel` and `pkgs.omarchyPkgs.omawrite` built with the caller's Nixpkgs. This is useful when matching a host's Hyprland version.

`nix flake check` builds the packages for the current system. The [Omareel check](packages/omareel/check.nix)
opens the launcher and editor offscreen and exports a synthetic clip. It checks the decoded color and frame count
without recording the desktop. Run `nix flake check --all-systems --no-build` to evaluate both architectures.

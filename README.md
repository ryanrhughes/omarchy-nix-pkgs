# Omarchy Nix packages

An independent collection of Nix packages for [Omarchy NixOS](https://github.com/ryanrhughes/omarchy-nixos).
Each [package](packages) has its own recipe and smoke test. Cinque chooses which apps ship
on the desktop and offline ISO. You can also use the collection directly on Linux with Nix.

## Use the collection

Cinque registers `omarchy-pkgs` with a pinned revision. On another system, register it once per user.

```sh
nix registry add omarchy-pkgs github:ryanrhughes/omarchy-nix-pkgs
```

Try an app without installing it, or add it to your user profile.

```sh
nix run omarchy-pkgs#omacalc
nix profile add omarchy-pkgs#omaview
```

| Task | Names in the registry |
| --- | --- |
| Files, writing and PDFs | `folio`, `plain`, `omawrite`, `signed` |
| Calculator and presentations | `omacalc`, `hype` |
| Images, video and screenshots | `omaview`, `omacut`, `omasnap`, `monologue`, `omareel` |
| Themes and local models | `aether`, `fantasi`, `flowtunes` |
| Terminal, networking and remote desktop | `ttfx`, `omarchy-speedtest`, `gliff` |

The desktop apps target x86_64 and ARM64 Linux, except Gliff, which targets x86_64.
The smoke tests run locally on the builder's architecture. Evaluating ARM64 on an
x86_64 builder checks the package definitions only.

## Desktop requirements

- **Omasnap** edits local images independently. Live capture needs a compatible
  Hyprland session with `hyprctl`. **Gliff** uses Hyprland and SSH.
- **Monologue** needs a camera and a PulseAudio-compatible audio server for recording.
  Graphical file pickers rely on the session's desktop portal.
- **Aether** can generate themes independently. Applying an Omarchy theme requires
  the desktop. Update the app through Nix.
- **Fantasi and Flowtunes** use Omarchy's local model tools and a configured image
  or music model. The packages do not download model weights.
- **Phone** uses the [Android control server](packages/omarchy-android-control).
  `nix build omarchy-pkgs#omarchy-android-control` produces Android bytecode
  under `result/share/omarchy-android-control/`. Cinque supplies the Phone client
  and launchers.

## Omarchy kernel

The x86_64 [recipe](packages/linux-omarchy/package.nix) builds Linux with the pinned
Omarchy patches and NixOS module signing. Cinque selects the kernel, initrd and
hardware drivers. Adding a kernel to a user profile cannot change the boot menu.

Build the kernel, modules and headers from the registry with
`nix build --no-link 'omarchy-pkgs#linux-omarchy^out,modules,dev'`.
To download all three outputs with compilation disabled, run
`nix run omarchy-pkgs#fetch-kernel` as a trusted Nix user. The helper uses the
collection's pinned kernel even when run outside a checkout. On an older
installation, use a reviewed commit in place of the registry alias, for example
`sudo nix run github:ryanrhughes/omarchy-nix-pkgs/REVISION#fetch-kernel`.

To verify the downloaded build from the same checkout, run

```sh
cat kernel-cache/public-key
./kernel-cache/fetch
nix build --no-link .#checks.x86_64-linux.linux-omarchy-smoke
```

Verify the [public key](kernel-cache/public-key) against a trusted revision first.
The fetch command adds the key only for this kernel build. It leaves system trust
settings unchanged. The [releases](https://github.com/ryanrhughes/omarchy-nix-pkgs/releases)
are keyed by the kernel output's store hash. Each contains four signed NARs,
including the generated configuration needed by the headers, and the patched
Linux source with its configuration. Standard dependencies come from nixpkgs.
Custom patches or a different nixpkgs revision can produce a different store path.

[GitHub Actions](.github/workflows/kernel.yml) checks kernel, flake and cache
changes on `main`. It restores an existing release with local builds disabled.
For a new kernel it builds and smoke-tests the package, then signs and verifies
the NARs before publishing. Manual dispatch runs the same checks. The
`kernel-cache` environment allows only `main` to access `KERNEL_CACHE_SIGNING_KEY`.
Keep the private key out of Git. Update the trusted public key in consumers
as part of a planned key rotation.

To update Linux, review the kernel.org hash, Omarchy revision, release, patch order
and driver fixes together. Build all three outputs and run the [smoke test](packages/linux-omarchy/check.nix).
Keep the flake lock aligned with Cinque. Retain existing release tags for older
installations. A signature from this cache authenticates Nix store contents.
UEFI Secure Boot and driver signing remain separate host policies.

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
Set `meta.description`, `meta.platforms` and, for a runnable program, `meta.mainProgram`.
Add `packages/<name>/check.nix` with an argument named after the package. Test the installed
program in isolation, using synthetic inputs where practical. See the [Omawrite test](packages/omawrite/check.nix).
The flake discovers the package and its check together.
For example, to test a new package named `example` from this checkout, run

```sh
git add packages/example
nix build .#example .#checks.x86_64-linux.example-smoke --no-link
nix flake check
```

The default overlay exposes the same recipes under `pkgs.omarchyPkgs` using the caller's
Nixpkgs. Keep this repository's Nixpkgs pin aligned with Cinque when updating the offline image.
Cinque's [project map](https://github.com/ryanrhughes/omarchy-nixos/blob/main/docs/project-map.md#where-to-edit)
covers catalog names, default apps and integration checks.

`nix flake check` builds the packages for the current system. The [Omareel check](packages/omareel/check.nix)
opens the launcher and editor offscreen and exports a synthetic clip. It checks the decoded color and frame count
without recording the desktop. Run `nix flake check --all-systems --no-build` to evaluate both architectures.

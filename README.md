# vtfedit-reloaded-flake

A Nix flake for [VTFEdit Reloaded](https://github.com/Sky-rym/VTFEdit-Reloaded).

## Usage

Run without installing:

```sh
nix run github:charles-mills/vtfedit-reloaded-flake
```

Install from another flake:

```nix
{
  inputs.vtfedit-reloaded-flake.url = "github:charles-mills/vtfedit-reloaded-flake";
}
```

Then use the package in a NixOS or Home Manager module:

```nix
{ inputs, pkgs, ... }:

{
  home.packages = [
    inputs.vtfedit-reloaded-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

## Wine options

Scale the GUI:

```sh
VTFEDIT_DPI=144 vtfedit-reloaded
```

Prefer Wine's Wayland driver:

```sh
VTFEDIT_WINE_GRAPHICS=wayland,x11 vtfedit-reloaded
```

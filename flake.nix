{
  description = "Nix flake for VTFEdit Reloaded";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      vtfedit-reloaded = pkgs.callPackage ./pkgs/vtfedit-reloaded.nix { };
    in
    {
      packages.${system} = {
        default = vtfedit-reloaded;
        inherit vtfedit-reloaded;
      };
    };
}

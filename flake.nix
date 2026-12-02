{
  description = "Nix packages for the Cog WPE browser and a patched WPEWebKit";

  inputs = {
    nixpkgs.url = "https://nixos.org/channels/nixos-unstable/nixexprs.tar.xz";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
    let
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
        packages = import ./default.nix { inherit pkgs; };
    }
  ) // {
    overlays.default = final: prev: import ./default.nix {
      pkgs = prev // { callPackage = final.callPackage; };
    };
  };
}

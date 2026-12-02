{ pkgs ? import <nixpkgs> { } }:

let
  scope = pkgs.lib.makeScope pkgs.newScope (self:
    pkgs.lib.packagesFromDirectoryRecursive {
      callPackage = self.callPackage;
      directory = ./pkgs;
    }
  );
in
removeAttrs scope [ "callPackage" "newScope" "overrideScope" "packages" ]

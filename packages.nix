# This file describes your repository contents.
# It should return a set of nix derivations
# and optionally the special attributes `lib`, `overlays`,
# `nixosModules`, `homeModules`, `darwinModules` and `flakeModules`.
# It should NOT import <nixpkgs>. Instead, you should take pkgs as an argument.
# Having pkgs default to <nixpkgs> is fine though, and it lets you use short
# commands such as:
#     nix-build -A mypackage

{
  pkgs ? import <nixpkgs> { },
}:
rec {
  # The `lib` names are special
  lib = import ./lib { inherit pkgs; }; # functions

  rocky-linux-10-cloudimg = pkgs.callPackage ./pkgs/rocky-linux-10-cloudimg {
    inherit (lib) buildVMA convertQcow2ToRaw;
  };
  ubuntu-jammy-server-cloudimg = pkgs.callPackage ./pkgs/ubuntu-jammy-server-cloudimg {
    inherit (lib) buildVMA convertQcow2ToRaw;
  };
  ubuntu-noble-server-cloudimg = pkgs.callPackage ./pkgs/ubuntu-noble-server-cloudimg {
    inherit (lib) buildVMA convertQcow2ToRaw;
  };
  ubuntu-resolute-server-cloudimg = pkgs.callPackage ./pkgs/ubuntu-resolute-server-cloudimg {
    inherit (lib) buildVMA convertQcow2ToRaw;
  };
}

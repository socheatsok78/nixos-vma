{ pkgs, ... }:
{
  buildVMA = pkgs.callPackage ./build-vma.nix { };
  convertQcow2ToRaw = pkgs.callPackage ./qcow2raw.nix { };
}

{
  nixpkgs ? (import ./lock.nix).nixpkgs,
  system ? builtins.currentSystem,
}@args:

let
  lib = import <nixpkgs/lib>;
  enableO3 = import ./o3-overlay.nix;
  enableLTO = import ./lto-overlay.nix;
  ltoFixes = import ./lto-fixes-overlay.nix;
in

import nixpkgs (
  lib.removeAttrs args [ "nixpkgs" ]
  // {
    overlays = [
      enableO3
      enableLTO
      ltoFixes
    ]
    ++ args.overlays or [ ];

    localSystem = lib.recursiveUpdate {
      inherit system;
      gcc.arch = "x86-64-v3";
    } args.localSystem or { };
  }
)

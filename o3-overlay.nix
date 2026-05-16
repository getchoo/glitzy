final: prev:

let
  inherit (final) lib;
  inherit (prev) stdenv;

  o3cc = stdenv.cc.overrideAttrs (prevAttrs: {
    postFixup =
      prevAttrs.postFixup or ""
      + lib.optionalString (!(prevAttrs.passthru.useO3 or false)) ''
        substituteInPlace $out/nix-support/add-hardening.sh \
          --replace-fail '-O2' '-O3'
      '';

    passthru = prevAttrs.passthru or { } // {
      useO3 = prevAttrs.passthru.useO3 or true;
    };
  });

  o3Stdenv = stdenv.override { cc = o3cc; };
in

{
  stdenv = if stdenv.hasCC then o3Stdenv else stdenv;
}

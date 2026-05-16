final: prev:

let
  inherit (prev) stdenv;

  o3cc = stdenv.cc.overrideAttrs (prevAttrs: {
    postFixup = prevAttrs.postFixup or "" + ''
      substituteInPlace $out/nix-support/add-hardening.sh \
        --replace-fail '-O2' '-O3'
    '';

    passthru = prevAttrs.passthru or { } // {
      useO3 = true;
    };
  });

  o3Stdenv = stdenv.override { cc = o3cc; };

  o3AlreadyApplied = stdenv.cc.passthru.useO3 or false;
in

{
  stdenv = if (stdenv.hasCC && !o3AlreadyApplied) then o3Stdenv else stdenv;
}

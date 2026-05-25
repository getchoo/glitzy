final: prev:

let
  inherit (prev) lib;

  disableLTO =
    pkg:
    pkg.overrideAttrs (prevAttrs: {
      env = prevAttrs.env or { } // {
        disableLTO = true;
      };
    });

  disableLTOFor = lib.mapAttrs (lib.const disableLTO);
in

disableLTOFor { inherit (prev) tcl-8_5 tcl-8_6 tcl-9_0; }

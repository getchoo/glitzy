final: prev:

let
  inherit (prev) stdenv;
  inherit (final) lib stdenvNoCC substitute;

  ltoCC = stdenv.cc.overrideAttrs (
    finalAttrs: prevAttrs:

    let
      inherit (finalAttrs.passthru)
        cc
        isGNU
        targetPrefix
        useLTO
        ;

      ltoApplied = prevAttrs.passthru.ltoApplied or false;

      ccWrapperTarget = ''
        source @out@/nix-support/add-hardening.sh

        # Add the flags for the C compiler proper.
        extraAfter=(''${hardeningCFlagsAfter[@]+"''${hardeningCFlagsAfter[@]}"} $NIX_CFLAGS_COMPILE_@suffixSalt@)
      '';

      ccWrapperReplacement = ''
        source @out@/nix-support/add-hardening.sh
        source @out@/nix-support/add-lto.sh

        # Add the flags for the C compiler proper.
        extraAfter=(''${hardeningCFlagsAfter[@]+"''${hardeningCFlagsAfter[@]}"} ''${ltoCFlags[@]+"''${ltoCFlags[@]}"} $NIX_CFLAGS_COMPILE_@suffixSalt@)
      '';
    in

    {
      wrapper =
        if (!ltoApplied && useLTO) then
          substitute {
            name = "cc-wrapper.sh";
            src = prevAttrs.wrapper;
            substitutions = [
              "--replace-fail"
              ccWrapperTarget
              ccWrapperReplacement
            ];
          }
        else
          prevAttrs.wrapper;

      installPhase =
        prevAttrs.installPhase or ""
        + lib.optionalString (!ltoApplied && useLTO && isGNU) ''
          # Wrap binaries that operate on LTO'd objects with their plugin
          export plugin="''${cc}/libexec/gcc/${stdenvNoCC.targetPlatform.config}/${cc.version}/liblto_plugin.so"
          for binary in ar ld nm ranlib; do
            rm $out/bin/${targetPrefix}''${binary}
            wrap ${targetPrefix}''${binary} ${./scripts/bintools-gnu-lto-wrapper.sh} ''${bintools}/bin/${targetPrefix}''${binary}
          done
        '';

      postFixup =
        prevAttrs.postFixup or ""
        + lib.optionalString (!ltoApplied && useLTO) ''
          substituteAll ${./scripts/cc-add-lto.sh} $out/nix-support/add-lto.sh
        '';

      passthru = prevAttrs.passthru or { } // {
        useLTO =
          lib.elem "--enable-lto" cc.configureFlags or [ ]
          && !(lib.hasSuffix "-patchelfed-ld-wrapper" finalAttrs.passthru.bintools.pname);
        ltoApplied = prevAttrs.passthru.ltoApplied or useLTO;
      };
    }
  );

  ltoStdenv = stdenv.override { cc = ltoCC; };
in

{
  stdenv = if stdenv.hasCC then ltoStdenv else stdenv;
}

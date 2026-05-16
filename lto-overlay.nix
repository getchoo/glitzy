final: prev:

let
  inherit (prev) lib stdenv;
  inherit (final) stdenvNoCC;

  ltoCC = stdenv.cc.overrideAttrs (
    finalAttrs: prevAttrs:

    let
      inherit (stdenvNoCC.hostPlatform) hasSharedLibraries;
      inherit (finalAttrs.passthru) cc isGNU targetPrefix;

      ltoAlreadyApplied = prevAttrs.passthru.useLTO or false;

      # LTO isn't available until we've bootstrapped up to Stage 4
      isFromBootstrap =
        pkg: pkg.passthru.isFromBootstrapFiles or pkg.passthru.isFromMinBootstrap or false;

      # TODO: This should be used instead...but doesn't currently work :(
      # isStage4 = !(isFromBootstrap stdenv.cc.bintools.bintools);
      isStage4 = lib.hasSuffix "-patchelfed-ld-wrapper" finalAttrs.passthru.bintools.pname;

      ccSupportsLTO = !(isFromBootstrap cc || isFromBootstrap cc.stdenv.cc.cc or { } || isStage4);
    in

    {
      installPhase =
        prevAttrs.installPhase or ""
        + lib.optionalString (hasSharedLibraries && ccSupportsLTO && !ltoAlreadyApplied) (
          ''
            echo " -flto=auto -fuse-linker-plugin" >> $out/nix-support/cc-cflags
          ''
          + lib.optionalString isGNU ''
            # Wrap binaries that operate on LTO'd objects with their plugin
            export plugin="''${cc}/libexec/gcc/${stdenvNoCC.targetPlatform.config}/${cc.version}/liblto_plugin.so"
            for binary in ar nm ranlib; do
              rm $out/bin/${targetPrefix}''${binary}
              wrap ${targetPrefix}''${binary} ${./gnu-bintools-lto-wrapper.sh} ''${bintools}/bin/${targetPrefix}''${binary}
            done

            # But avoid double wrapping `ld`
            echo " --plugin=$plugin" >> $out/nix-support/cc-ldflags
          ''
        );

      passthru = prevAttrs.passthru or { } // {
        useLTO = prevAttrs.passthru.useLTO or true;
      };
    }
  );
in

{
  stdenv = if stdenv.hasCC then stdenv.override { cc = ltoCC; } else stdenv;
}

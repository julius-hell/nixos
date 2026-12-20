{
  lib,
  stdenv,
  fetchurl,
}:

let
  version = "0.1.20";
  sources = {
    x86_64-linux = {
      url = "https://releases.herdr.dev/core/${version}/herdr-core-linux-x86_64.tar.gz";
      sha256 = "ac6b86890c451a37584620aaa438b71bc0d0bd430a2e7c1d7e095f052c414e74";
    };
    aarch64-darwin = {
      url = "https://releases.herdr.dev/core/${version}/herdr-core-macos-aarch64.tar.gz";
      sha256 = "e58985d3fef6e909f33d3c5a4426e4898c81564a557d4636591cec9e3a06af26";
    };
  };
in
stdenv.mkDerivation (
  {
    pname = "herdr-core";
    inherit version;

    src = fetchurl sources.${stdenv.hostPlatform.system};
    sourceRoot = ".";
    dontStrip = true;

    installPhase =
      if stdenv.hostPlatform.isDarwin then
        # On macOS upstream runs the core from its signed "Herdr Core.app", so privacy permissions
        # (Full Disk Access etc.) follow the bundle's identity. Kept out of Applications/, since it
        # has no UI and nix-darwin would list it among the apps.
        ''
          runHook preInstall
          mkdir -p "$out/libexec" "$out/bin"
          cp -R "Herdr Core.app" "$out/libexec/"
          ln -s "../libexec/Herdr Core.app/Contents/MacOS/herdr-core" "$out/bin/herdr-core"
          ln -s herdr-core "$out/bin/hc"
          runHook postInstall
        ''
      else
        ''
          runHook preInstall
          install -Dm755 herdr-core "$out/bin/herdr-core"
          ln -s herdr-core "$out/bin/hc"
          runHook postInstall
        '';

    meta = {
      description = "Terminal server and CLI for the Herdr desktop app";
      homepage = "https://herdr.dev/core/";
      license = lib.licenses.asl20;
      mainProgram = "hc";
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = builtins.attrNames sources;
    };
  }
  # Leave the code-signed bundle exactly as shipped
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin { dontFixup = true; }
)

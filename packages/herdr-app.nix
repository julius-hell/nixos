{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  fontconfig,
  freetype,
  libxkbcommon,
  libxcb,
  wayland,
  vulkan-loader,
  zlib,
}:

let
  version = "0.1.15";
  sources = {
    x86_64-linux = {
      url = "https://releases.herdr.dev/app/${version}/herdr-app-linux-x86_64.tar.gz";
      sha256 = "f99e1e04be82c0e10b2f69ee7403ca34386f480d92511df5865af4703e7655dd";
    };
    aarch64-darwin = {
      url = "https://releases.herdr.dev/app/${version}/herdr-app-macos-aarch64.tar.gz";
      sha256 = "3633ea5d868ea410f84dfbb77a26205de331f4df52fdb3fb006b2b3978458459";
    };
  };
in
stdenv.mkDerivation (
  {
    pname = "herdr-app";
    inherit version;

    src = fetchurl sources.${stdenv.hostPlatform.system};
    sourceRoot = if stdenv.hostPlatform.isDarwin then "." else "herdr-app";

    nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
    buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
      stdenv.cc.cc.lib
      fontconfig
      freetype
      libxkbcommon
      libxcb
      wayland
      zlib
    ];
    # GPUI and wgpu load these at runtime rather than linking them directly.
    runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
      vulkan-loader
      wayland
      libxkbcommon
      libxcb
    ];
    dontStrip = true;

    installPhase =
      if stdenv.hostPlatform.isDarwin then
        # Herdr.app finds herdr-core through the login shell's PATH, which includes the Nix profile.
        ''
          runHook preInstall
          mkdir -p "$out/Applications" "$out/bin"
          cp -R Herdr.app "$out/Applications/"
          ln -s ../Applications/Herdr.app/Contents/MacOS/Herdr "$out/bin/herdr-app"
          runHook postInstall
        ''
      else
        ''
          runHook preInstall
          install -Dm755 herdr-app "$out/bin/herdr-app"
          # Keeping the icon away from the binary also disables the self-updater.
          install -Dm644 herdr-app.svg "$out/share/icons/hicolor/scalable/apps/herdr-app.svg"
          mkdir -p "$out/share/applications"
          cat > "$out/share/applications/herdr-app.desktop" <<EOF
          [Desktop Entry]
          Type=Application
          Name=Herdr
          Comment=Terminals and coding agents that keep running
          Exec=$out/bin/herdr-app
          Icon=herdr-app
          Terminal=false
          Categories=Development;
          StartupWMClass=herdr-app
          EOF
          runHook postInstall
        '';

    meta = {
      description = "Desktop app for terminals and coding agents";
      homepage = "https://herdr.dev/";
      license = lib.licenses.asl20;
      mainProgram = "herdr-app";
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = builtins.attrNames sources;
    };
  }
  # Leave the code-signed bundle exactly as shipped
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin { dontFixup = true; }
)

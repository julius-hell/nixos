# TradeSkillMaster desktop app (WoW auction data sync), from the upstream AppImage.
# The in-app updater can't replace a Nix store path; bump version and hash here instead.
# Latest release: curl -sI https://desktop-backend.tradeskillmaster.com/app-downloads/linux
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "tradeskillmaster";
  version = "1.0.17";

  src = fetchurl {
    url = "https://tsm-desktop-app-builds-production.nyc3.cdn.digitaloceanspaces.com/versions/${version}/TradeSkillMaster.AppImage";
    hash = "sha256-TRGQfn4uoU4DoUDnBDYh3P/CuETVwHDC2vlBRyxnw9Q=";
  };

  contents = appimageTools.extractType2 { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${contents}/TradeSkillMaster.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/TradeSkillMaster.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    cp -r ${contents}/usr/share/icons $out/share
  '';

  meta = {
    description = "TradeSkillMaster desktop application";
    homepage = "https://tradeskillmaster.com";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}

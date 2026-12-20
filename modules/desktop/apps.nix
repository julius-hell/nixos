# Graphical end-user applications
{ lib, pkgs, ... }:

let
  # Battle.net was installed via two non-Steam shortcuts, which left it split across two Proton
  # prefixes: the installer's (program files) and the launcher's (settings, login, World of Warcraft).
  # Run it the way Steam did, but through umu so Steam doesn't have to be running.
  steamCompatData = "/home/julius/.local/share/Steam/steamapps/compatdata";
  battlenetInstall = "${steamCompatData}/4288566559/pfx/drive_c";
  battlenet = pkgs.writeShellScriptBin "battlenet" ''
    export WINEPREFIX="${steamCompatData}/2696908087"
    export PROTONPATH="${pkgs.proton-ge-bin.steamcompattool}"
    export GAMEID=0
    exec ${pkgs.umu-launcher}/bin/umu-run \
      "${battlenetInstall}/Program Files (x86)/Battle.net/Battle.net Launcher.exe" "$@"
  '';
  battlenetDesktopItem = pkgs.makeDesktopItem {
    name = "battlenet";
    desktopName = "Battle.net";
    exec = "${battlenet}/bin/battlenet";
    # Icon that Proton extracted from the launcher exe
    icon = "${battlenetInstall}/proton_shortcuts/icons/256x256/apps/1AC2_Battle.net Launcher.0.png";
    categories = [ "Game" ];
  };

  tradeskillmaster = pkgs.callPackage ../../packages/tradeskillmaster.nix { };
in
{
  # Steam's NixOS module also enables 32-bit graphics and controller support.
  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  environment.systemPackages = with pkgs; [
    battlenet
    battlenetDesktopItem
    brave
    curseforge
    # Discord reads hotkeys through X11 XInput2, so it must run on XWayland despite NIXOS_OZONE_WL
    (discord.override { commandLineArgs = "--ozone-platform=x11"; })
    easyeffects
    gridcraft
    herdr
    (callPackage ../../packages/herdr-app.nix { })
    (callPackage ../../packages/herdr-core.nix { })
    obsidian
    rpi-imager
    spotify
    teams-for-linux
    thunderbird
    telegram-desktop
    tradeskillmaster
  ];

  # Flatpaks are managed declaratively by nix-flatpak (flake input); anything installed
  # by hand that isn't listed here is removed on the next rebuild.
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    packages = [
      # Prebuilt upstream release; the nixpkgs package often isn't cached and compiles from source
      "com.bambulab.BambuStudio"
    ];
  };
  # Flatpak enables fonts.fontDir, which bakes a font path into Xwayland and makes it an
  # uncached local build. Keep the stock (cached) Xwayland; apps find fonts via fontconfig anyway.
  programs.xwayland.defaultFontPath = "";

  # Without a default, xdg-open falls back to a hardcoded browser list (none installed) and fails
  xdg.mime.defaultApplications = {
    "text/markdown" = "dev.zed.Zed.desktop";
    # 3D printing files -> Bambu Studio (Flatpak)
    "model/3mf" = "com.bambulab.BambuStudio.desktop";
    "application/vnd.ms-3mfdocument" = "com.bambulab.BambuStudio.desktop";
    "model/stl" = "com.bambulab.BambuStudio.desktop";
    "model/step" = "com.bambulab.BambuStudio.desktop";
    "model/obj" = "com.bambulab.BambuStudio.desktop";
    "application/prs.wavefront-obj" = "com.bambulab.BambuStudio.desktop";
    "application/x-amf" = "com.bambulab.BambuStudio.desktop";
    "x-scheme-handler/bambustudio" = "com.bambulab.BambuStudio.desktop";
  };

  # Run EasyEffects in the background (no window) for the whole graphical session (started by UWSM)
  systemd.user.services.easyeffects = {
    description = "EasyEffects audio processing";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [
      "graphical-session.target"
      "pipewire.service"
    ];
    serviceConfig = {
      ExecStart = "${pkgs.easyeffects}/bin/easyeffects --hide-window";
      ExecStop = "${pkgs.easyeffects}/bin/easyeffects --quit";
      Restart = "on-failure";
    };
  };

  # Start TradeSkillMaster with the graphical session. Whether it opens a window or goes to the
  # tray is TSM's own "On launch" setting.
  systemd.user.services.tradeskillmaster = {
    description = "TradeSkillMaster desktop app";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${lib.getExe tradeskillmaster} --no-sandbox";
      Restart = "on-failure";
    };
  };
  # TSM's own "Run at startup" writes ~/.config/autostart/tradeskillmaster.desktop pointing at the
  # bare Electron binary in the store, which can't run outside the AppImage wrapper. Mask the unit
  # UWSM generates from it so it doesn't fail (or double-start) at every login.
  systemd.user.services."app-tradeskillmaster@autostart".enable = false;
}

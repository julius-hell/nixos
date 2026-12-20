# Host "julius-mbp": MacBook Pro (Apple Silicon) running macOS, managed with nix-darwin
{ pkgs, ... }:

{
  imports = [ ../../modules/darwin ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  networking.hostName = "julius-mbp";

  # Owner of per-user settings (macOS defaults, Homebrew, ...); darwin-rebuild itself runs as root
  system.primaryUser = "juliushell";

  environment.systemPackages = with pkgs; [
    brave
    claude-code
    (callPackage ../../packages/herdr-app.nix { })
    (callPackage ../../packages/herdr-core.nix { })
  ];

  # nix-darwin release this machine was set up with; keeps stateful behaviour compatible.
  # Do NOT change this on upgrades, see `darwin-help` (system.stateVersion).
  system.stateVersion = 7;
}

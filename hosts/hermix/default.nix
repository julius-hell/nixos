# Host "hermix": barebone headless QEMU VM with only the base modules (SSH, mDNS, bash) running Hermes Agent
{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    ./hermes.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "hermix";

  # Accept store paths built elsewhere, so the desktop can build and deploy hermix
  # (nixos-rebuild --target-host); julius already has sudo, so this grants nothing new
  nix.settings.trusted-users = [ "julius" ];

  # Git is otherwise configured in dev/, which this host doesn't import
  environment.systemPackages = [ pkgs.git ];

  # First NixOS version installed on this machine; keeps stateful data compatible.
  # Do NOT change this on upgrades, see `man configuration.nix` (system.stateVersion).
  system.stateVersion = "26.11"; # Did you read the comment?
}

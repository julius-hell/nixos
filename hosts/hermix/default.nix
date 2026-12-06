# Host "hermix": barebone headless QEMU VM with only the base modules (SSH, mDNS, bash)
{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "hermix";

  # Git is otherwise configured in dev/, which this host doesn't import
  environment.systemPackages = [ pkgs.git ];

  # First NixOS version installed on this machine; keeps stateful data compatible.
  # Do NOT change this on upgrades, see `man configuration.nix` (system.stateVersion).
  system.stateVersion = "26.11"; # Did you read the comment?
}

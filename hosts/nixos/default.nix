# Host "nixos": the Hyprland desktop.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    ../../modules/workstation.nix
  ];

  boot.loader.grub.enable = false;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";

  networking.networkmanager.settings."connection-wake-on-lan" = {
    "match-device" = "interface-name:enp8s0";
    "ethernet.wake-on-lan" = 64; # Magic packet
  };

  # Local voice dictation (module imported for all hosts in flake.nix)
  programs.hex.enable = true;

  # First NixOS version installed on this machine; keeps stateful data compatible.
  # Do NOT change this on upgrades, see `man configuration.nix` (system.stateVersion).
  system.stateVersion = "26.05"; # Did you read the comment?
}

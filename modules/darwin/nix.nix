{ config, pkgs, ... }:

{
  # Nix came from the official nixos.org installer, so nix-darwin manages the daemon and nix.conf
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  environment.shellAliases = {
    rebuild = ''find "$HOME/projects/nixos-config" -type f -name '*.nix' -exec ${pkgs.nixfmt}/bin/nixfmt {} + && sudo darwin-rebuild switch --flake "$HOME/projects/nixos-config#${config.networking.hostName}"'';
  };
}

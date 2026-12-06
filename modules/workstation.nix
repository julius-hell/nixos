# Graphical workstation on top of the base modules: desktop, dev tooling, shell, secrets and home services
{
  imports = [
    ./core/secrets.nix
    ./desktop/apps.nix
    ./desktop/hyprland.nix
    ./dev
    ./security/1password.nix
    ./security/keyring.nix
    ./services/backup.nix
    ./services/printing.nix
    ./services/storage.nix
    ./services/tailscale.nix
    ./shell
  ];
}

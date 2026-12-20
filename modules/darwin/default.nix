# Base modules for macOS machines (nix-darwin); everything else under modules/ is NixOS-only
{
  imports = [
    ./1password.nix
    ./nix.nix
  ];
}

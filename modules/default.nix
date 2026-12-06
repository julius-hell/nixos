# Base modules shared by every machine (headless-safe)
{
  imports = [
    ./core/locale.nix
    ./core/networking.nix
    ./core/nix.nix
    ./core/users.nix
    ./shell
  ];
}

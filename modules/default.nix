# Base modules shared by every machine; keep this minimal (hermix uses only these)
{
  imports = [
    ./core/locale.nix
    ./core/networking.nix
    ./core/nix.nix
    ./core/users.nix
    ./services/avahi.nix
  ];
}

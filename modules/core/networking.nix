{ ... }:

{
  networking.networkmanager.enable = true;

  # SSH server: public key login only (authorized keys in core/users.nix), no root login
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}

{ ... }:

{
  # Don't forget to set a password with `passwd`.
  users.users.julius = {
    isNormalUser = true;
    description = "julius";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "scanner"
      "lp"
    ];
    # SSH login (key only, see core/networking.nix)
    openssh.authorizedKeys.keyFiles = [ ../../ssh-jh.pub ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOE5qIahaWiwfH/igTchu8ruo+MRmbdxVfaW72eMvQUH herdr-mobile"
    ];
  };
}

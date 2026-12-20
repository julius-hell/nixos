{ ... }:

let
  # Where 1Password's SSH agent listens on macOS, relative to $HOME
  agentSock = "Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";
in
{
  # 1Password only works from /Applications (and its CLI integration only with /usr/local/bin/op),
  # so these modules copy both there instead of linking them into "Nix Apps"
  programs._1password.enable = true;
  programs._1password-gui.enable = true;

  # Use 1Password as the SSH agent (also enable it in 1Password > Settings > Developer)
  programs.ssh.extraConfig = ''
    Host *
      IdentityAgent "~/${agentSock}"
  '';
  environment.variables.SSH_AUTH_SOCK = "$HOME/${agentSock}";
}

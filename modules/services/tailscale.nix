{ ... }:

{
  # Tailscale daemon (run `sudo tailscale up` once to log in)
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=julius" ];
  };
}

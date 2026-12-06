{ ... }:

{
  # mDNS: resolve *.local hostnames via Avahi (opens UDP 5353 in the firewall)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}

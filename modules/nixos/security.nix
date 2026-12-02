{ pkgs, ... }:
{
  networking.firewall = {
    enable = true;

    # phone services
    allowedTCPPorts = [
      1716
      22000
      47984
      47989
      47990
      48010
    ];
    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
    allowedUDPPorts = [
      1716
      21027
      22000
      47998
      47999
      48000
      48002
      48010
    ];
    allowedUDPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];

    # local
    interfaces.eno1 = {
      allowedTCPPorts = [
        2234
        8580
        22446
      ];
      allowedUDPPorts = [ 22446 ];
    };
  };

  # DNS over TLS (Quad9)
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "true";
      DNSOverTLS = "true";
      Domains = [ "~." ];
      LLMNR = "false";
      MulticastDNS = "false";
      # fallback dns (ik cloudflare bad, what else is there?)
      FallbackDNS = [
        "1.1.1.2#security.cloudflare-dns.com"
        "1.0.0.2#security.cloudflare-dns.com"
      ];
    };
  };
  networking.nameservers = [
    "9.9.9.9#dns.quad9.net"
    "149.112.112.112#dns.quad9.net"
  ];

  # Split DNS
  networking.networkmanager.ensureProfiles.profiles."Wired connection 1" = {
    connection = {
      id = "Wired connection 1";
      uuid = "703ee60f-2666-3bef-840a-118d3aa6ea36";
      type = "ethernet";
      interface-name = "eno1";
      autoconnect = true;
      dns-over-tls = 0;
    };
    ipv4 = {
      method = "auto";
      ignore-auto-dns = true;
      dns = "10.0.0.138;";
      dns-search = "~home;";
      dns-priority = 50;
    };
    ipv6 = {
      method = "auto";
      ignore-auto-dns = true;
      dns-search = "~home;";
      dns-priority = 50;
    };
  };

  networking.networkmanager.dispatcherScripts = [
    {
      source = pkgs.writeShellScript "nm-no-default-route-eno1" ''
        if [ "$1" = "eno1" ] && [ "$2" = "up" ]; then
          ${pkgs.systemd}/bin/resolvectl default-route eno1 no || true
        fi
      '';
      type = "basic";
    }
  ];
}

{ consts, ... }:
{
  networking = {
    networkmanager = {
      enable = true;
      # dns = "none";
      dns = "systemd-resolved";
    };
    useDHCP = false;
    dhcpcd.enable = false;
    # nameservers = consts.networking.nameserver.defaults;

    hostId = consts.networking.hostId;

    # firewall configuration
    firewall = {
      enable = true;
      allowPing = true;
      # open ports in the firewall
      allowedTCPPorts = consts.networking.firewall.allowedTCPPorts;
      allowedUDPPorts = consts.networking.firewall.allowedUDPPorts;
    };
  };

  # systemd DNS resolver configuration
  services.resolved = {
    enable = true;
    settings = {
      Resolve = {
        Domains = [ "~." ];
        FallbackDNS = consts.networking.nameserver.fallback;
      };
    };
  };

  # user groups update
  users.users.${consts.user.name}.extraGroups = [ "networkmanager" ];
}

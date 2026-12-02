{user, hostname, ...}:
{
  networking = {
    hostName = hostname;

    nameservers = [ "192.168.0.1" "127.0.0.1" "1.1.1.1" "8.8.8.8" ];

    networkmanager.enable = true;
    wireless.enable = true;
    firewall.enable = false;

    resolvconf.extraOptions = [
      "nameserver 8.8.8.8"
    ];

    
    defaultGateway = {
      address = "192.168.0.1";
      interface = "eno1";
    };

    interfaces."eno1" = {
      useDHCP = false;
      
      macAddress = "B4:2E:99:F2:5F:29";
      
      ipv4.addresses = [
      { address = "192.168.0.19"; prefixLength = 24; }
      ];
      
      wakeOnLan.enable = true;
      wakeOnLan.policy = ["magic"];
    };

  };

  services = {
    netbird.enable = true;
    tailscale.enable = false;
    openssh.enable = true;
  };

  services.tailscale.extraSetFlags = [ "--operator=${user}" ];

  # pain
  boot.kernel.sysctl."net.ipv4.conf.eno1.ignore_routes_with_linkdown" = 1;

}

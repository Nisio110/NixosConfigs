{user, hostname, ...}:
{
  networking = {
    hostName = hostname;

    networkmanager.enable = true;
    firewall.enable = false;

    resolvconf.extraOptions = [
      "nameserver 8.8.8.8"
      "nameserver 127.0.0.1"
      "nameserver 192.168.0.1"
      "nameserver 1.1.1.1"
    ];

    interfaces."eno1".wakeOnLan = {
      enable = true;
      policy = ["magic"];
    };
  };
    services = {
      netbird.enable = true;
      tailscale.enable = false;
      openssh.enable = true;
    };

    services.tailscale.extraSetFlags = [ "--operator=${user}" ];
}

{pkgs, ...}:
{
  users.users.oisin = {
    isNormalUser = true;
    extraGroups = [
      "wheel"  # root
      "libvirtd" 
      "docker" # root
      "networkmanager"
      "video"
      "input" 
      "audio" 
      "dialout"
      "wireshark"
      "nginx"
    ];
    shell = pkgs.zsh;
  };
}

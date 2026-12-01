# SITS OUTSIDE OF NGINX CONFIGURATION BECAUSE 
# MOONLIGHT IS MADE BY BUMS
# probably fine


{pkgs, homeDir, user, ...}:
let 
  dataDir = "/var/lib/sunshine";
  configDir = "${homeDir}/.config/sunshine";
  monitorName = "Sunshine";
  outputName = "Virtual-${monitorName}";
  virtualMonitor = "sunshine-virtual-monitor.service";
in {
  systemd.tmpfiles.rules = [
    "d ${dataDir} 0755 ${user} users -"
    "d ${configDir} 0755 ${user} users -"

  ];
  environment.systemPackages = [ pkgs.kdePackages.krfb ];

  systemd.user.services.sunshine-virtual-monitor = {
    description = "KWin virtual monitor for Sunshine";
    requisite = [ "plasma-kwin_wayland.service" ];
    wants = [ "pipewire.socket" ];
    after = [ "plasma-kwin_wayland.service" "pipewire.socket" ];
    before = [ "plasma-plasmashell.service" ];
    partOf = [ "sunshine.service" ];
    unitConfig.StopWhenUnneeded = true;
    serviceConfig = {
      Type = "exec";
      ExecStart = "${pkgs.kdePackages.krfb}/bin/krfb-virtualmonitor --name ${monitorName}";
      ExecStartPost = pkgs.writeShellScript "wait-for-sunshine-output" ''
        until ${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor -j \
          | ${pkgs.jq}/bin/jq -e --arg output ${outputName} \
              'any(.outputs[]; .name == $output and .connected and (.enabled != false))' >/dev/null; do
          ${pkgs.coreutils}/bin/sleep 0.2
        done
      '';
      TimeoutStartSec = "20s";
    };
  };

  systemd.user.services.sunshine = {
    requires = [ virtualMonitor ];
    after = [ virtualMonitor ];
  };

  services.sunshine = {
    enable = true;
    package = pkgs.sunshine;
    autoStart = true;
    settings = {
      # == general ==
      locale = "en_GB";
      sunshine_name = "Tetocorp HQ";
      min_log_level = "info";
      system_tray = "disabled";

      # == audio/video ==
      output_name = outputName;
      audio_sink = "alsa_output.pci-0000_08_00.4.analog-stereo";
      max_bitrate = "0";
      minimum_fps_target = "60";

      # == network ==
      bind_address = "192.168.0.19";
      address_family = "ipv4";
      port = 5050;
      origin_web_ui_allowed = "wan";
      csrf_allowed_origins = "https://stream.tetocorp.ie";
      #wan_encryption_mode = "1";
      #lan_envryption_mode = "1";
      ping_timeout = "30000";
      #cert = "/var/lib/ssl/tetocorp.crt";
      #pkey = "/var/lib/ssl/tetocorp.key";

      # == config files ==
      # only set if you have a file you want to drop in here
      #file_apps = "${dataDir}/apps.json";
      #credentials_file = "${dataDir}/sunshine_state.json";
      #log_path = "${dataDir}/sunshine.log";
      #file_state = "${configDir}/sunshine_state.json";

      # == nvidia ==
      encoder = "nvenc";
      hevc_mode = "0";
      av1_mode = "1";
      capture = "kwin";
    };
    
  };

}

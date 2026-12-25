{pkgs, user, ...}:{
  environment.systemPackages = [pkgs.openssl];

  systemd.tmpfiles.rules = [
    "d /var/lib/ssl/    0750 nginx nginx -"
    "d /var/lib/ssl/ca/ 0711 root  root  -"
  ];

  # install the cert 
  security.pki.certificateFiles = [ ./tetocorp-ca.crt ];


  # Runs exactly once, ever: the CA must stay stable so client trust
  # doesn't break every time the leaf cert rotates.
  systemd.services."generate-ca" = {
    description = "Certificate authority for self signed SSL";
    wantedBy    = [ "multi-user.target" ];
    before      = [ "tetocorp-ssl.service" ];
    path        = [ pkgs.openssl ];

    unitConfig = {ConditionPathExists = "!/var/lib/ssl/ca/ca.key";};

    serviceConfig = {
      Type             = "oneshot";
      RemainAfterExit  = true;
      Slice            = "teto-infra.slice";
    };

    script = ''
      openssl genrsa \
        -out /var/lib/ssl/ca/ca.key 4096

      openssl req -x509 -new \
        -key /var/lib/ssl/ca/ca.key \
        -out /var/lib/ssl/ca/ca.crt \
        -days 3650 \
        -subj \
      "/C=IE"\
      "/ST=Dublin"\
      "/O=tetocorp"\
      "/CN=tetocorp CA"\
        -addext "basicConstraints=critical,CA:TRUE" \
        -addext "keyUsage=critical,keyCertSign,cRLSign"
    '';
  };

  systemd.services."ssl-tetocorp" = {
    after    = [ "NetworkManager.service" "generate-ca.service" ];
    wants    = [ "generate-ca.service" ];
    partOf   = [ "teto.slice" ];
    wantedBy = [ "teto.slice" ];
    path     = [ pkgs.openssl pkgs.coreutils ];

    serviceConfig = {
      Type  = "oneshot";
      Slice = "teto-infra.slice";
    };

    script = ''
      # Generate RSA key
      openssl genrsa \
        -out /var/lib/ssl/tetocorp.key 4096

      # Create a Certificate Signing Request (CSR) containing domain info
      openssl req -new \
        -key /var/lib/ssl/tetocorp.key \
        -out /var/lib/ssl/tetocorp.csr \
        \
        -subj \
          "/C=IE           \
          /ST=Dublin       \
          /O=tetocorp      \
          /CN=tetocorp.ie" \
        -addext \
          "subjectAltName=           \
            DNS:www.tetocorp.ie,      \
            DNS:tetocorp.ie,          \
            DNS:watch.tetocorp.ie,    \
            DNS:browse.tetocorp.ie,   \
            DNS:sonarr.tetocorp.ie,   \
            DNS:radarr.tetocorp.ie,   \
            DNS:prowlarr.tetocorp.ie, \
            DNS:torrent.tetocorp.ie,  \
            DNS:vpn.tetocorp.ie,      \
            DNS:notes.tetocorp.ie,    \
            DNS:todo.tetocorp.ie,     \
            DNS:manga.tetocorp.ie,    \
            DNS:cloudflare-bypass.tetocorp.ie,\
            DNS:print.tetocorp.ie,    \
            DNS:stream.tetocorp.ie,   \
            IP:192.168.0.19"

      # Create the SSL certificate
      # -req             : treat input as csr instead of a crt
      # -days 3          : valid for n days
      # -copy_extensions : without this, subjectAltName from the CSR is
      #                    silently dropped from the issued certificate
      openssl x509 \
        -req \
        -days 3 \
        -in /var/lib/ssl/tetocorp.csr \
        -CA /var/lib/ssl/ca/ca.crt \
        -CAkey /var/lib/ssl/ca/ca.key \
        -CAcreateserial \
        -copy_extensions copy \
        -out /var/lib/ssl/tetocorp.crt

      chown oisin:users \
        /var/lib/ssl/tetocorp.key \
        /var/lib/ssl/tetocorp.csr \
        /var/lib/ssl/tetocorp.crt
      
      systemctl restart nginx
    '';
  };

  # -days 3 means the leaf cert must be re-signed on that cadence;
  # Type=oneshot has no restart behavior of its own, so a timer drives it.
  systemd.timers."ssl-tetocorp" = {
    description = "Rotate tetocorp.ie leaf certificate every 3 days";
    wantedBy    = [ "timers.target" ];
    timerConfig = {
      OnBootSec       = "1min";
      OnUnitActiveSec = "3d";
      Persistent      = true;
    };
  };
}

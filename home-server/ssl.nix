{pkgs, user, ...}:
let
  CERT_VALID_DAYS = "3";
  CA_VALID_DAYS = "3650"; # 10 years
in {
  environment.systemPackages = [pkgs.openssl];

  systemd.tmpfiles.rules = [
    "d /var/lib/ssl/    0750 nginx nginx -"
    "d /var/lib/ssl/ca/ 0711 root  root  -"
  ];

  # install the cert 
  security.pki.certificateFiles = [ ../ca.crt ];


  # Avoid regeneration of the CA unless absolutely necessary 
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
        -days ${CA_VALID_DAYS} \
        -subj 
          "\
          /C=IE\
          /ST=Dublin\
          /O=tetocorp\
          /CN=tetocorp CA\
          "\
        -addext 
          "\
          basicConstraints=\
          critical,\
          CA:TRUE\
          "\
        -addext 
          "\
          keyUsage=\
          critical,\
          keyCertSign,\
          cRLSign\
          "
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
      slice = "teto-infra.slice";
    };

    script = ''
      # Create the RSA private key
      openssl genrsa -out /var/lib/ssl/ssl.key 4096

      # Create a certificate signing request (CSR) containing domain info
      openssl req -new \
        -key /var/lib/ssl/ssl.key \
        -out /var/lib/ssl/teto.csr \
        -subj \
      "\
      /C=IE\
      /ST=Dublin\
      /O=tetocorp\
      /CN=tetocorp.ie\
      "\
        -addext \
      "\
      subjectAltName=\
      DNS:www.tetocorp.ie,\
      DNS:tetocorp.ie,\
      DNS:watch.tetocorp.ie,\
      DNS:browse.tetocorp.ie,\
      DNS:sonarr.tetocorp.ie,\
      DNS:radarr.tetocorp.ie,\
      DNS:prowlarr.tetocorp.ie,\
      DNS:torrent.tetocorp.ie,\
      DNS:vpn.tetocorp.ie,\
      DNS:notes.tetocorp.ie,\
      DNS:todo.tetocorp.ie,\
      DNS:manga.tetocorp.ie,\
      DNS:cloudflare-bypass.tetocorp.ie,\
      DNS:print.tetocorp.ie,\
      DNS:stream.tetocorp.ie,\
      IP:192.168.0.19\
      "

      # Create the public SSL certificate
      # -req             : treat input as CSR instead of a CRT
      # -days 3          : valid for n days
      # -copy_extensions : without this, subjectAltName from the CSR is
      #                    silently dropped from the issued certificate
      openssl x509 \
        -req \
        -days ${CERT_VALID_DAYS} \
        -in /var/lib/ssl/teto.csr \
        -CA /var/lib/ssl/ca/ca.crt \
        -CAkey /var/lib/ssl/ca/ca.key \
        -CAcreateserial \
        -copy_extensions copy \
        -out /var/lib/ssl/teto.crt

      chown nginx:nginx \
        /var/lib/ssl/teto.crt \
        /var/lib/ssl/ssl.key \
      systemctl restart nginx
    '';
  };

  # Renew the cert once it expires
  systemd.timers."ssl-tetocorp" = {
    description = "rotate tetocorp.ie certificate every 3 days";
    wantedBy    = [ "timers.target" ];
    timerConfig = {
      onBootSec       = "1min";
      onUnitActiveSec = "${CERT_VALID_DAYS}d";
      Persistent      = true;
    };
  };
}

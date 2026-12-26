{pkgs, user, ...}:{
  environment.systemPackages = [pkgs.openssl];

  systemd.tmpfiles.rules = [
    "d /var/lib/ssl/    0750 nginx nginx -"
    "d /var/lib/ssl/ca/ 0711 root  root  -"
  ];

  # install the cert 
  security.pki.certificateFiles = [ ./tetocorp-ca.crt ];


  let 
    CERT_VALID_DAYS = 3;
    CA_VALID_DAYS = 3650; # 10 years
  in {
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
          -subj "\
            /C=IE\
            /ST=Dublin\
            /O=tetocorp\
            /CN=tetocorp CA\
          "\
          -addext "\
            basicConstraints=\
              critical,\
              CA:TRUE\
          "\
          -addext "\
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
        # create the rsa private key
        openssl genrsa -out /var/lib/ssl/ssl.key 4096

        # create a certificate signing request (csr) containing domain info
        openssl req -new \
          -key /var/lib/ssl/ssl.key \
          -out /var/lib/ssl/tetocorp.csr \
          -subj "\
            /c=ie\
            /st=dublin\
            /o=tetocorp\
            /cn=tetocorp.ie\
          "\
          -addext "\
            subjectaltname=\
              dns:www.tetocorp.ie,\
              dns:tetocorp.ie,\
              dns:watch.tetocorp.ie,\
              dns:browse.tetocorp.ie,\
              dns:sonarr.tetocorp.ie,\
              dns:radarr.tetocorp.ie,\
              dns:prowlarr.tetocorp.ie,\
              dns:torrent.tetocorp.ie,\
              dns:vpn.tetocorp.ie,\
              dns:notes.tetocorp.ie,\
              dns:todo.tetocorp.ie,\
              dns:manga.tetocorp.ie,\
              dns:cloudflare-bypass.tetocorp.ie,
              dns:print.tetocorp.ie,\
              dns:stream.tetocorp.ie,\
              ip:192.168.0.19\
          "

        # create the public ssl certificate
        # -req             : treat input as csr instead of a crt
        # -days 3          : valid for n days
        # -copy_extensions : without this, subjectaltname from the csr is
        #                    silently dropped from the issued certificate
        openssl x509 \
          -req \
          -days ${CERT_VALID_DAYS} \
          -in /var/lib/ssl/tetocorp.csr \
          -ca /var/lib/ssl/ca/ca.crt \
          -cakey /var/lib/ssl/ca/ca.key \
          -cacreateserial \
          -copy_extensions copy \
          -out /var/lib/ssl/tetocorp.crt

        chown oisin:users /var/lib/ssl/tetocorp.crt
        systemctl restart nginx
      '';
    };

    # -days 3 means the leaf cert must be re-signed on that cadence;
    # type=oneshot has no restart behavior of its own, so a timer drives it.
    systemd.timers."ssl-tetocorp" = {
      description = "rotate tetocorp.ie certificate every 3 days";
      wantedby    = [ "timers.target" ];
      timerconfig = {
        onbootsec       = "1min";
        onunitactivesec = "3d";
        persistent      = true;
      };
    };
  };
}

{
  inputs,
  pkgs,
  ...
}: {
  virtualisation.oci-containers.containers = {
    "borg-ui" = {
      image = "ainullcode/borg-ui:2.4.11@sha256:70bfe36419502ffee1ae26a505d9e9de913855ca1e16c2d11efd24d2c12d4596"; # renovate
      serviceName = "borg-ui";
      dependsOn = ["borg-redis"];

      environment = {
        PORT = "8081";
        PUID = "1001";
        PGID = "1001";
        TZ = "Europe/Paris";
        REDIS_HOST = "borg-redis";
        REDIS_PORT = "6379";
        REDIS_DB = "0";
      };

      volumes = [
        "/srv/docker/borg-ui.friloux.me/data:/data"
        "/srv/docker/borg-ui.friloux.me/cache:/home/borg/.cache/borg"
        "/etc/localtime:/etc/localtime:ro"
      ];

      # Publié par la passerelle pangolin (borg-ui.friloux.me), via newt sur
      # le réseau web : plus de route sur le traefik local. Derrière le SSO
      # pangolin avec 2FA, en plus du login borg-ui : une faille dans son
      # auth donnerait la main sur les archives hors-site (#120).
      labels = {
        # ainullcode/borg-ui declares its own HEALTHCHECK (curl on $PORT)
        "stc.docker/health-cmd-in-image" = "true";
        "stc.docker/health-watch" = "true";
      };

      networks = ["borg-ui" "web"];
    };

    "borg-redis" = {
      image = "redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"; # renovate
      serviceName = "borg-redis";

      extraOptions = inputs.stc.lib.docker.mkHealthCheck {
        cmd = "redis-cli ping";
        startPeriod = "10s";
      };

      labels = {
        "traefik.enable" = "false";
        "stc.docker/health-watch" = "true";
      };

      networks = ["borg-ui"];
    };
  };

  users.groups.borg-ui = {
    gid = 1001;
  };
  users.users.borg-ui = {
    createHome = false;
    isSystemUser = true;
    uid = 1001;
    group = "borg-ui";
    shell = "${pkgs.shadow}/bin/nologin";
  };

  systemd = {
    services."docker-network-borg-ui" =
      inputs.stc.lib.docker.mkNetwork pkgs "borg-ui"
      // {
        wantedBy = [
          "borg-ui.service"
          "borg-redis.service"
        ];
      };

    tmpfiles.rules = [
      "d /srv/docker/borg-ui.friloux.me/data 0750 borg-ui borg-ui -"
      "d /srv/docker/borg-ui.friloux.me/cache 0750 borg-ui borg-ui -"
    ];
  };
}

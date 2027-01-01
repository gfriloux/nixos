{
  config,
  inputs,
  pkgs,
  ...
}: {
  sops.secrets."services/immich/env" = {};

  virtualisation.oci-containers.containers = {
    "immich-server" = {
      image = "altran1502/immich-server:v4.0.1@sha256:f77527b0defb6cb2a031913d654664096258383d80888cae77c15661b9593907"; # renovate
      serviceName = "immich-server";
      dependsOn = ["immich-postgres" "immich-redis"];

      environmentFiles = [
        config.sops.secrets."services/immich/env".path
      ];

      environment = {
        DB_HOSTNAME = "immich-postgres";
        DB_USERNAME = "immich";
        DB_DATABASE_NAME = "immich";
        REDIS_HOSTNAME = "immich-redis";
        TZ = "Europe/Paris";
      };

      volumes = [
        "/srv/docker/photos.friloux.me/upload:/usr/src/app/upload"
        "/etc/localtime:/etc/localtime:ro"
      ];

      # L'image déclare son propre HEALTHCHECK (immich-healthcheck, même ping),
      # mais sans période de démarrage : sur le disque SMR, un boot lent passerait
      # unhealthy et le health-watch tuerait le conteneur. On le redéfinit pour
      # le startPeriod.
      extraOptions = inputs.stc.lib.docker.mkHealthCheck {
        cmd = "curl -f http://localhost:2283/api/server/ping";
        startPeriod = "60s";
      };

      # Publié par la passerelle pangolin (photos.friloux.me), via newt sur le
      # réseau web : plus de route sur le traefik local. immich ne limite pas
      # les essais de connexion ; le crowdsec de skitarii bannit après une
      # rafale de POST en 401 (LePresidente/http-generic-401-bf).
      labels."stc.docker/health-watch" = "true";

      networks = ["immich" "web"];
    };

    "immich-postgres" = {
      # Mise à jour manuelle uniquement — suivre les release notes Immich avant tout upgrade
      image = "ghcr.io/immich-app/postgres:17-vectorchord0.5.3-pgvector0.8.1";
      serviceName = "immich-postgres";

      environmentFiles = [
        config.sops.secrets."services/immich/env".path
      ];

      environment = {
        POSTGRES_USER = "immich";
        POSTGRES_DB = "immich";
        POSTGRES_INITDB_ARGS = "--data-checksums";
      };

      extraOptions = inputs.stc.lib.docker.mkHealthCheck {
        cmd = "pg_isready -U immich -d immich";
        startPeriod = "30s";
      };

      volumes = [
        "/srv/docker/photos.friloux.me/db:/var/lib/postgresql/data"
      ];

      labels = {
        "traefik.enable" = "false";
        "stc.docker/health-watch" = "true";
      };

      networks = ["immich"];
    };

    "immich-redis" = {
      image = "redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2"; # renovate
      serviceName = "immich-redis";

      extraOptions = inputs.stc.lib.docker.mkHealthCheck {
        cmd = "redis-cli ping";
        startPeriod = "10s";
      };

      labels = {
        "traefik.enable" = "false";
        "stc.docker/health-watch" = "true";
      };

      networks = ["immich"];
    };
  };

  systemd = {
    # The disk is SMR: throughput collapses while everything starts at boot,
    # and postgres misses the default start timeout.
    services."docker-immich-postgres".serviceConfig.TimeoutStartSec = "300";

    services."docker-network-immich" =
      inputs.stc.lib.docker.mkNetwork pkgs "immich"
      // {
        wantedBy = [
          "immich-server.service"
          "immich-postgres.service"
          "immich-redis.service"
        ];
      };

    tmpfiles.rules = [
      "d /srv/docker/photos.friloux.me/upload 0750 0 0 -"
      "d /srv/docker/photos.friloux.me/db 0750 immich-postgres immich-postgres -"
    ];
  };

  # 999 is postgres's uid/gid inside the image, which runs without a `user`
  # override. This account only names that id so the tmpfiles rule can give
  # it the datadir; another number locks postgres out of its own data.
  users.groups."immich-postgres" = {
    gid = 999;
  };
  users.users."immich-postgres" = {
    createHome = false;
    isSystemUser = true;
    uid = 999;
    group = "immich-postgres";
    shell = "${pkgs.shadow}/bin/nologin";
  };
}

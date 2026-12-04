{
  config,
  inputs,
  pkgs,
  ...
}: let
  # Les services que newt publie, tous sur le réseau web.
  webConsumers = [
    "docker-newt.service"
    "mealie.service"
    "papra.service"
    "borg-ui.service"
    "uptime-kuma.service"
    "wow-cp-bookstack.service"
  ];
in {
  sops = {
    secrets = {
      "services/newt/id" = {};
      "services/newt/secret" = {};
    };
    templates."newt.env".content = ''
      PANGOLIN_ENDPOINT=https://pangolin.friloux.me
      NEWT_ID=${config.sops.placeholder."services/newt/id"}
      NEWT_SECRET=${config.sops.placeholder."services/newt/secret"}
    '';
  };

  # Tunnel sortant vers la passerelle pangolin de skitarii : rien n'est publié
  # ici. Sur le réseau web, newt joint les conteneurs par leur nom
  # (mealie:9000), sans passer par le traefik local.
  virtualisation.oci-containers.containers.newt = {
    image = "docker.io/fosrl/newt:1.21.0@sha256:f73152e6397df90f399878ed980405e4c4d22cb69d241cb5fb14f8a3b129c84f"; # renovate
    environmentFiles = [config.sops.templates."newt.env".path];
    # Écrit quand le ping vers la passerelle passe, supprimé quand le tunnel
    # tombe : le healthcheck suit l'état du tunnel, pas seulement le process.
    environment.HEALTH_FILE = "/tmp/healthy";
    networks = ["web"];
    extraOptions = inputs.stc.lib.docker.mkHealthCheck {
      cmd = "test -f /tmp/healthy";
      startPeriod = "30s";
    };
    labels."stc.docker/health-watch" = "true";
  };

  # Créé autrefois par la relic traefik, retirée depuis que tout passe par
  # la passerelle. Le script ne recrée pas un réseau existant.
  systemd.services."docker-network-web" =
    inputs.stc.lib.docker.mkNetwork pkgs "web"
    // {
      requiredBy = webConsumers;
      before = webConsumers;
    };
}

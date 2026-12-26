{
  config,
  pkgs,
  ...
}: let
  key = config.sops.secrets."ssh/keys/github-minitel".path;

  # Loaded in place of the global config, so it includes it first and only
  # overrides the identity.
  gitconfig = pkgs.writeText "minitel.gitconfig" ''
    [include]
    	path = ${config.xdg.configHome}/git/config
    [user]
    	name = gfriloux-minitel
    	email = 339742790+gfriloux-minitel@users.noreply.github.com
    	signingKey = ${key}
    [gpg]
    	format = ssh
    [core]
    	sshCommand = ssh -F /dev/null -i ${key} -o IdentitiesOnly=yes -o IdentityAgent=none
  '';
in {
  sops.secrets = {
    "ssh/keys/github-minitel" = {};
    "github/minitel/token" = {};
  };

  # `minitel git push`, `minitel gh pr create`: the command runs as the
  # gfriloux-minitel GitHub account, for agents working without the YubiKey.
  # -F /dev/null above: with the user's ssh config, the connection would reuse
  # the multiplexed github.com socket and push as gfriloux.
  home.packages = [
    (pkgs.writeShellScriptBin "minitel" ''
      export GIT_CONFIG_GLOBAL=${gitconfig}
      # gh reads GH_TOKEN first, but other tools read GITHUB_TOKEN: a session
      # that carries the owner's token must not leak it into bot commands.
      unset GITHUB_TOKEN
      GH_TOKEN="$(cat ${config.sops.secrets."github/minitel/token".path})"
      export GH_TOKEN
      exec "$@"
    '')
  ];
}

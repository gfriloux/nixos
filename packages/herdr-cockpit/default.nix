{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "herdr-cockpit";
  version = "1.10.9";

  src = fetchFromGitHub {
    owner = "quaresc";
    repo = "cockpit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qxiWxF2qVkCBFAs7NHIWVdjnWWH8wHaR+KgoBMX+PX8=";
  };

  # The workspace is not at the repo root, and the cli crate include_str!s
  # plugin/hooks/tools.ts from above it: the whole repo has to stay the source.
  sourceRoot = "${finalAttrs.src.name}/herdr/tui";

  cargoHash = "sha256-BROkj9xSjrgwjKY2aJ4ErHM2OCA0CqKx4fdM4uHrL3s=";

  cargoBuildFlags = ["-p" "cockpit-cli"];

  # The test suite drives a live herdr and a hub; neither exists in the sandbox.
  doCheck = false;

  # Same tree as upstream's install.sh lays out. The binary finds its scripts
  # two levels above itself only when its own folder is called `bin`, and the
  # Herdr layout it installs in `app/` beside that `herdr/` folder.
  postInstall = ''
    root=$out/share/cockpit
    mkdir -p $root/herdr/bin $root/plugin
    cp -R ../../app $root/app
    cp -R ../../codex $root/codex
    cp -R ../../plugin/skills $root/plugin/skills
    find .. -mindepth 1 -maxdepth 1 ! -name tui -exec cp -R {} $root/herdr/ \;
    mv $out/bin/cockpit $root/herdr/bin/cockpit
    ln -s $root/herdr/bin/cockpit $out/bin/cockpit
    # Without it the hub takes the binary for a stale one and tries to
    # download the release's over it, into the read-only store.
    echo ${finalAttrs.version} > $root/herdr/bin/.version
  '';

  meta = {
    description = "Hub and CLI behind the cockpit layout of the Herdr app";
    homepage = "https://github.com/quaresc/cockpit";
    license = lib.licenses.mit;
    mainProgram = "cockpit";
    platforms = lib.platforms.linux;
  };
})

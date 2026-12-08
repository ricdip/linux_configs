{ pkgs, ... }:

let
  entrypoint = pkgs.writeShellScript "opencode-entrypoint" ''
    set -euo pipefail

    HOST_UID="''${HOST_UID:?}"
    HOST_GID="''${HOST_GID:?}"

    set +e
    opencode "$@"
    STATUS=$?
    set -e

    echo "Fixing file ownership..."

    chown -R -h "$HOST_UID:$HOST_GID" \
      /workspace \
      /root/.config/opencode \
      /root/.local/share/opencode \
      /root/.local/state/opencode

    exit "$STATUS"
  '';
  opencodeImage = "ghcr.io/anomalyco/opencode:latest";
in
{
  # opencode: AI coding agent built for the terminal
  home.packages = [
    (pkgs.writeShellScriptBin "opencode-sandbox" ''
      set -euo pipefail

      PROJECT="$(pwd -P)"
      SANDBOX="$HOME/.local/share/opencode-sandbox"

      mkdir -p "$SANDBOX/config"
      mkdir -p "$SANDBOX/data"
      mkdir -p "$SANDBOX/state"

      exec docker run --rm -it \
        --pids-limit=256 \
        --env HOST_UID="$(id -u)" \
        --env HOST_GID="$(id -g)" \
        --mount "type=bind,src=$PROJECT,dst=/workspace" \
        --mount "type=bind,src=$SANDBOX/config,dst=/root/.config/opencode" \
        --mount "type=bind,src=$SANDBOX/data,dst=/root/.local/share/opencode" \
        --mount "type=bind,src=$SANDBOX/state,dst=/root/.local/state/opencode" \
        --mount "type=bind,src=${entrypoint},dst=/entrypoint.sh,readonly" \
        --workdir /workspace \
        --entrypoint /bin/sh \
        ${opencodeImage} \
        /entrypoint.sh
    '')
  ];
}

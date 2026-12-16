#!/usr/bin/env bash
set -euo pipefail

image='semgrep/semgrep:1.179.0@sha256:cab19964e6c93019934252a9cd591d9b27df1e5b5d1734b26f4069ae51c295f8'

# Hosted runners can have expired Docker Hub credentials. This public image
# must still resolve to exactly the same digest on a clean, anonymous retry.
if ! docker pull "$image"; then
  config=$(mktemp -d "$RUNNER_TEMP/semgrep-docker.XXXXXXXX")
  docker --config "$config" pull "$image"
fi

wrapper="$RUNNER_TEMP/lolys-semgrep"
{
  printf '#!/usr/bin/env bash\nset -euo pipefail\nimage=%q\n' "$image"
  cat <<'SCANNER'
mounts=(--mount "type=bind,source=$PWD,target=$PWD,readonly")
if [[ "$PWD" != "$GITHUB_WORKSPACE" ]]; then
  mounts+=(--mount "type=bind,source=$GITHUB_WORKSPACE,target=$GITHUB_WORKSPACE,readonly")
fi
exec docker run --rm --pull=never "${mounts[@]}" --workdir "$PWD" \
  --env SEMGREP_SEND_METRICS=off --env SEMGREP_ENABLE_VERSION_CHECK=0 \
  --entrypoint semgrep "$image" "$@"
SCANNER
} > "$wrapper"
chmod +x "$wrapper"
echo "SEMGREP_BIN=$wrapper" >> "$GITHUB_ENV"

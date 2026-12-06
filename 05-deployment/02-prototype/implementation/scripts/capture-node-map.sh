#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

if [[ ! -f compose.yaml ]]; then
  echo "ERROR: compose.yaml not found in $PROJECT_DIR" >&2
  exit 2
fi
if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker command is not installed" >&2
  exit 2
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "ERROR: Docker Compose plugin is not available" >&2
  exit 2
fi
if ! command -v ip >/dev/null 2>&1; then
  echo "ERROR: iproute2 (ip command) is required" >&2
  exit 2
fi
if [[ -z "${NODE_MAP_EVIDENCE_DIR:-}" ]] && ! mountpoint -q /srv/b2bplatform; then
  echo "ERROR: /srv/b2bplatform data disk is not mounted; refusing to store evidence on the system disk" >&2
  exit 3
fi

COMPOSE_ARGS=(-f compose.yaml)
if [[ -f compose.application.yaml ]]; then
  COMPOSE_ARGS+=(-f compose.application.yaml)
fi

# Validate the effective Compose model without printing environment values.
docker compose "${COMPOSE_ARGS[@]}" config --quiet

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
BASE_DIR="${NODE_MAP_EVIDENCE_DIR:-/srv/b2bplatform/evidence/node-map}"
OUT_DIR="$BASE_DIR/$STAMP"
mkdir -p "$OUT_DIR"
chmod 700 "$BASE_DIR" "$OUT_DIR"

{
  echo "Prototype node map evidence"
  echo "Captured at UTC: $(date -u -Is)"
  echo "Hostname: $(hostname)"
  echo "FQDN: $(hostname -f 2>/dev/null || true)"
  echo "Compose project: b2bplatform-prototype"
  echo "Compose files: ${COMPOSE_ARGS[*]}"
  echo "Evidence directory: $OUT_DIR"
  echo
  echo "NOTE: This snapshot contains infrastructure addressing data."
  echo "It deliberately excludes container environment variables and secrets."
  echo "A public/NAT IP may not appear on VM interfaces; verify it with the provider."
} > "$OUT_DIR/metadata.txt"

{
  echo "### Link-layer interfaces and MAC addresses"
  ip -br link
  echo
  echo "### IPv4/IPv6 interfaces"
  ip -br address
  echo
  echo "### IPv4 routes"
  ip -4 route show
  echo
  echo "### IPv6 routes"
  ip -6 route show
  echo
  echo "### DNS resolver"
  if command -v resolvectl >/dev/null 2>&1; then
    resolvectl dns || true
    resolvectl domain || true
  elif [[ -r /etc/resolv.conf ]]; then
    cat /etc/resolv.conf
  fi
} > "$OUT_DIR/host-network.txt"

docker compose "${COMPOSE_ARGS[@]}" config --services > "$OUT_DIR/compose-services.txt"

printf 'container_id\tcontainer_name\tcompose_service\tcompose_project\timage_reference\timage_id\tstate\tstarted_at_utc\timage_repo_digests\n' > "$OUT_DIR/containers.tsv"
printf 'container_id\tcontainer_name\tcompose_service\tnetwork_name\tipv4\tipv6\tdns_aliases\n' > "$OUT_DIR/container-network-addresses.tsv"
printf 'container_id\tcontainer_name\tcompose_service\tcontainer_port_protocol\thost_bind_ip\thost_port\n' > "$OUT_DIR/published-ports.tsv"
printf 'network_id\tnetwork_name\tdriver\tsubnet\tgateway\tinternal\tcompose_network_key\n' > "$OUT_DIR/docker-networks.tsv"

# Query the Compose project label directly so optional-profile containers are included too.
mapfile -t CONTAINER_IDS < <(docker ps -aq --filter "label=com.docker.compose.project=b2bplatform-prototype" | sort -u)

for container_id in "${CONTAINER_IDS[@]}"; do
  [[ -n "$container_id" ]] || continue

  row="$(docker inspect --format '{{.Id}}|{{.Name}}|{{index .Config.Labels "com.docker.compose.service"}}|{{index .Config.Labels "com.docker.compose.project"}}|{{.Config.Image}}|{{.Image}}|{{.State.Status}}|{{.State.StartedAt}}' "$container_id")"
  IFS='|' read -r id name service project image_ref image_id state started_at <<< "$row"
  name="${name#/}"
  repo_digests="$(docker image inspect --format '{{join .RepoDigests ","}}' "$image_id" 2>/dev/null || true)"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$id" "$name" "$service" "$project" "$image_ref" "$image_id" "$state" "$started_at" "$repo_digests" \
    >> "$OUT_DIR/containers.tsv"

  network_rows="$(docker inspect --format '{{range $name, $net := .NetworkSettings.Networks}}{{$name}}|{{$net.IPAddress}}|{{$net.GlobalIPv6Address}}|{{join $net.Aliases ","}}{{"\n"}}{{end}}' "$container_id")"
  while IFS='|' read -r network_name ipv4 ipv6 aliases; do
    [[ -n "${network_name:-}" ]] || continue
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$id" "$name" "$service" "$network_name" "$ipv4" "$ipv6" "$aliases" \
      >> "$OUT_DIR/container-network-addresses.tsv"
  done <<< "$network_rows"

  port_rows="$(docker inspect --format '{{range $containerPort, $bindings := .NetworkSettings.Ports}}{{if $bindings}}{{range $bindings}}{{$containerPort}}|{{.HostIp}}|{{.HostPort}}{{"\n"}}{{end}}{{else}}{{$containerPort}}|NOT_PUBLISHED|NOT_PUBLISHED{{"\n"}}{{end}}{{end}}' "$container_id")"
  while IFS='|' read -r container_port host_ip host_port; do
    [[ -n "${container_port:-}" ]] || continue
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$id" "$name" "$service" "$container_port" "$host_ip" "$host_port" \
      >> "$OUT_DIR/published-ports.tsv"
  done <<< "$port_rows"

done

# Enumerate all Compose project networks, including networks created by Compose
# that currently have no attached container (e.g. before an overlay service starts).
mapfile -t NETWORK_IDS < <(docker network ls -q --filter "label=com.docker.compose.project=b2bplatform-prototype" | sort -u)

for network_id in "${NETWORK_IDS[@]}"; do
  [[ -n "$network_id" ]] || continue
  network_row="$(docker network inspect --format '{{.Name}}|{{.Driver}}|{{range .IPAM.Config}}{{.Subnet}}|{{.Gateway}}{{end}}|{{.Internal}}|{{index .Labels "com.docker.compose.network"}}' "$network_id")"
  IFS='|' read -r network_name driver subnet gateway internal compose_network_key <<< "$network_row"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$network_id" "$network_name" "$driver" "$subnet" "$gateway" "$internal" "$compose_network_key" \
    >> "$OUT_DIR/docker-networks.tsv"
  docker network inspect "$network_id" > "$OUT_DIR/network-$network_id.json"
done

chmod 600 "$OUT_DIR"/*
echo "Node map evidence captured: $OUT_DIR"
echo "=== HOST NETWORK ==="
cat "$OUT_DIR/host-network.txt"
for file in docker-networks.tsv containers.tsv container-network-addresses.tsv published-ports.tsv; do
  echo "=== $file ==="
  cat "$OUT_DIR/$file"
done
echo "Review this snapshot and transfer verified values into the Prototype node map."

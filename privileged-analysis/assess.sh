#!/usr/bin/env bash
set -euo pipefail
trap 'echo "INCOMPLETE: check the Docker service, containers and permissions." >&2' ERR
here=$(cd -- "$(dirname -- "$0")" && pwd)
unset DOCKER_CONTEXT
export DOCKER_HOST=unix:///var/run/docker.sock
file="$here/../environment/docker-compose.yml"
[[ -f $file ]] || { echo "Place privileged-analysis beside environment in the repository." >&2; exit 2; }
compose() { docker compose -p itiss006 -f "$file" "$@"; }
fail=0
check() {
  local result=PASS
  if [[ "$2" != "$3" ]]; then result=REVIEW; fail=1; fi
  printf '%s | %s | %s | %s\n' "$1" "${2:-unknown}" "$3" "$result"
}
echo '# ITISS-006 | Container isolation review'
echo
date -u '+Run on %Y-%m-%d at %H:%M:%S UTC'
echo
docker version --format 'Docker Engine {{.Server.Version}}'
echo
echo 'Control | Observed | Expected | Result'
echo '---|---|---|---'
network=$(docker network inspect itiss006_lab -f "{{.Internal}}")
check "Internal bridge" "$network" true
check 'SELinux' "$(getenforce)" Enforcing
for svc in c1 c2; do
  id=$(compose ps -q "$svc")
  [[ $id =~ ^[a-f0-9]{12,64}$ ]] || { echo "INCOMPLETE: expected one running $svc" >&2; exit 2; }
  values=$(docker inspect --format '{{.HostConfig.Privileged}} {{.HostConfig.ReadonlyRootfs}} {{len .Mounts}} {{len .HostConfig.PortBindings}} {{eq .HostConfig.PidMode "host"}} {{.HostConfig.Memory}} {{.HostConfig.PidsLimit}} {{range .HostConfig.CapDrop}}{{.}}{{end}}' "$id")
  read -r privileged readonlyfs mounts ports hostpid memory pids dropped <<< "$values"
  check "$svc privileged" "$privileged" false
  check "$svc read-only root" "$readonlyfs" true
  check "$svc mounts" "$mounts" 0
  check "$svc published port bindings" "$ports" 0
  check "$svc shares host PID namespace" "$hostpid" false
  check "$svc memory (bytes)" "$memory" 100663296
  check "$svc PID limit" "$pids" 64
  check "$svc dropped capabilities" "$dropped" ALL
  status=$(docker exec "$id" cat /proc/1/status)
  uid=$(awk '/^Uid:/{print $3}' <<< "$status")
  caps=$(awk '/^CapEff:/{print $2}' <<< "$status")
  nnp=$(awk '/^NoNewPrivs:/{print $2}' <<< "$status")
  check "$svc PID 1 effective UID" "$uid" 65534
  check "$svc PID 1 effective capabilities" "$caps" 0000000000000000
  check "$svc PID 1 no new privileges" "$nnp" 1
done
echo
if ((fail)); then echo 'REVIEW: investigate differences before handover.'; exit 1; fi
echo 'PASS: both services match the checked baseline controls.'

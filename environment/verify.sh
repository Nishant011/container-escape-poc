#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh" || exit 1
date -u
echo "$PRETTY_NAME"
git --version
docker version --format 'Docker Engine {{.Server.Version}}'
docker compose version
for svc in docker auditd; do
  systemctl is-active --quiet "$svc" || die "$svc inactive"
  echo "$svc active"
done
auditctl -s | grep -E '^enabled[[:space:]]+[12]$' || die "Check kernel auditing"
mode=$(getenforce)
echo "SELinux $mode"
[[ $mode == Enforcing ]] || echo "WARNING: review SELinux before testing."
echo "Cgroup filesystem: $(stat -fc %T /sys/fs/cgroup)"
docker image inspect alpine:3.23 --format '{{json .RepoDigests}}'
compose ps
[[ $(docker network inspect itiss006_lab --format '{{.Internal}}') == true ]] || die 'Network is not internal'
for service in c1 c2; do
  id=$(compose ps -q "$service")
  [[ -n $id ]] || die "$service missing"
  flags=$(docker inspect -f '{{.State.Running}} {{.HostConfig.Privileged}} {{.HostConfig.ReadonlyRootfs}} {{len .Mounts}} {{len .NetworkSettings.Networks}} {{len .HostConfig.PortBindings}}' "$id")
  [[ $flags == 'true false true 0 1 0' ]] || die "$service unexpected settings: $flags"
  compose exec -T "$service" sh -ec 'test "$(id -u)" = 65534 && grep -Eq "^CapEff:[[:space:]]+0+$" /proc/self/status && grep -Eq "^NoNewPrivs:[[:space:]]+1$" /proc/self/status'
  echo "$service baseline verified"
done
for i in {1..5}; do
  if compose exec -T c1 nslookup -type=A c2 && compose exec -T c2 nslookup -type=A c1; then
    echo 'PASS: ITISS-006 baseline and DNS verified'
    exit 0
  fi
  sleep 1
done
die 'Container DNS failed'

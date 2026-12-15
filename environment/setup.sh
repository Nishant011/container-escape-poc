#!/usr/bin/env bash
source "$(dirname -- "$0")/common.sh" || exit 1
trap 'echo "Setup failed at line $LINENO. Check the preceding error." >&2' ERR
for pkg in podman-docker docker docker-common docker-engine; do
  if rpm -q "$pkg" >/dev/null; then die "$pkg already installed. Review the conflict before continuing. Nothing removed."; fi
done
dnf -y install git audit policycoreutils dnf-plugins-core
if [[ ! -s /etc/yum.repos.d/docker-ce.repo ]]; then
  dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
fi
echo 'Check the Docker signing key before accepting: 060A 61C5 1B55 8A7F 742B 77AA C52F EB6B 621E 9F35'
dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
systemctl enable auditd
if ! systemctl is-active --quiet auditd; then
  /sbin/service auditd start
fi
compose config -q
compose pull
compose up -d
bash verify.sh

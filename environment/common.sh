set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
die() { echo "STOP: $*" >&2; exit 1; }
source /etc/os-release
[[ $ID == centos && ${VERSION_ID%%.*} == 10 ]] || die "Use your CentOS Stream 10 VM."
(( EUID == 0 )) || die "Run with sudo bash $0"
unset DOCKER_CONTEXT DOCKER_HOST
export DOCKER_HOST=unix:///var/run/docker.sock
compose() { docker compose -p itiss006 -f docker-compose.yml "$@"; }

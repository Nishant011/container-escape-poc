# ITISS-006 | CentOS Stream 10 baseline
Maintainer — Soumya Kanti Nandi, branch `soumya`.

Use a dedicated VirtualBox VM with sudo and a unique Compose project name reserved for this lab (`itiss006`). Take a powered-off snapshot before installation. Use NAT temporarily with no port forwarding. Disable other adapters, shared folders and clipboard integration for testing. Never use a production host.

![Lab architecture](architecture.png)

## Install
From this directory run `sudo bash setup.sh`. Review DNF transactions and compare the signing fingerprint with [Docker's CentOS guide](https://docs.docker.com/engine/install/centos/). Stop on unexpected removals. The script adds the Docker CE repository if absent, installs packages, enables Docker and auditd at boot and starts two containers. It leaves SELinux and audit rules unchanged. If auditd cannot start because the service helper is absent, reboot and rerun setup. For package conflicts use a clean VM or review the conflict individually.

## Verify and hand off
Disconnect the VM network cable after downloading dependencies. Run `sudo bash verify.sh`. Check for PASS and review SELinux warnings. Save a redacted screenshot under screenshots/. Record the date, Docker version, Alpine digest and cgroup filesystem. The image tag can change between pulls. Compare digests across team VMs. The checks cover active auditing and baseline settings. Custom detection rules and alert validation belong to the monitoring module.

Power off and snapshot the installed system as ITISS006-ready. After a reboot or restore run `sudo docker compose -p itiss006 -f docker-compose.yml up -d --pull never` here, then verify again. Each teammate can repeat installation on a dedicated VM. Keep VM disks, credentials and raw logs out of Git.

## Cleanup
Run `sudo bash cleanup.sh` to remove this Compose project's containers and network. Installed packages, images and services remain. Restore the original snapshot for a full rollback after saving any evidence you need.

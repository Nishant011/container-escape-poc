# Member 2 | Container privilege and isolation review

Nishant Baghele · PGCP-ITISS-006 · branch `nishant`

Determine whether the two running services still match the restrictions defined by Member 1. The scripts read local Docker state and print selected fields. They never create privileged containers or change the host configuration. Both services are hardened baselines. The privileged comparison below is conceptual.

## Run on the dedicated CentOS Stream 10 VM

Keep this folder beside environment/. Use the installed lab and cached image. Disconnect the VM network before testing. From the repository root run these lines in Bash.

```bash
sudo docker compose -p itiss006 -f environment/docker-compose.yml up -d --pull never
sudo bash environment/verify.sh
set -o pipefail
sudo bash privileged-analysis/assess.sh | tee privileged-analysis/results.md
```

A complete report contains 24 control rows and a final PASS or REVIEW. An incomplete report is not a pass. If the first verification fails, record the error and check with Soumya. For a REVIEW, compare each mismatch with the approved Compose file, agree on a fix and repeat the review. Preserve earlier evidence separately. Do not relax a control to make a test pass.

If the mentor requires the separate cgroup applicability note, run this on the VM.

```bash
bash privileged-analysis/cgroup-review.sh | tee privileged-analysis/cgroup-results.txt
```

## Explain the differences in the viva

- Privileged mode gives a container broad capabilities and device access. Here both services should report privileged=false. This flag alone cannot establish isolation.
- CapDrop=ALL is a configuration choice. CapEff is the effective capability mask of a running process. A zero mask means PID 1 has no effective capabilities at the time sampled.
- Effective UID 65534 shows PID 1 runs as a non-root user. NoNewPrivs=1 limits privilege gains when executing a new program.
- A read-only root filesystem restricts writes. Separate mounts could still be writable, so check mount count independently.
- A private PID namespace separates process visibility from the host. An internal bridge and zero published port bindings are additional network controls. DNS is tested separately by Member 1.
- Resource limits constrain memory and process count. These checks do not prove resistance to all denial-of-service scenarios.
- A control mismatch is a configuration finding. It does not demonstrate an escape. SELinux status is host-wide and does not confirm a particular container label.

## Evidence and handover

Save screenshots of the baseline verification and complete report under screenshots/. Fill in report.md. Share test times and deviations with Anjani. Keep baseline checks separate from alert counts in Adarsh's evaluation. Review screenshots for private information before committing. Open a pull request from nishant into main.

References — [Docker runtime privileges](https://docs.docker.com/engine/containers/run/), [Linux cgroup v2](https://docs.kernel.org/admin-guide/cgroup-v2.html).

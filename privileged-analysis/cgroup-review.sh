#!/usr/bin/env bash
set -euo pipefail
types=$(findmnt -rn -o FSTYPE)
v1=no
v2=no
if grep -qx cgroup <<< "$types"; then v1=yes; fi
if grep -qx cgroup2 <<< "$types"; then v2=yes; fi
date -u
echo "Visible mounts on the VM: v1=$v1, v2=$v2"
case "$v1:$v2" in
 no:yes) echo "v2 only. Classic v1 release_agent is not applicable to the observed hierarchy.";;
 yes:yes) echo "Hybrid hierarchy. Record both versions. Applicability undetermined.";;
 yes:no) echo "v1 observed. Applicability undetermined. Version alone does not prove exposure.";;
 *) echo "Unknown hierarchy. Check that you ran this on the VM." ; exit 2;;
esac

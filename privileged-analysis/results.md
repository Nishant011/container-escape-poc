# ITISS-006 | Container isolation review

Run on 2026-12-26 at 12:54:34 UTC

Docker Engine 29.10.2

Control | Observed | Expected | Result
---|---|---|---
Internal bridge | true | true | PASS
SELinux | Enforcing | Enforcing | PASS
c1 privileged | false | false | PASS
c1 read-only root | true | true | PASS
c1 mounts | 0 | 0 | PASS
c1 published port bindings | 0 | 0 | PASS
c1 shares host PID namespace | false | false | PASS
c1 memory (bytes) | 100663296 | 100663296 | PASS
c1 PID limit | 64 | 64 | PASS
c1 dropped capabilities | ALL | ALL | PASS
c1 PID 1 effective UID | 65534 | 65534 | PASS
c1 PID 1 effective capabilities | 0000000000000000 | 0000000000000000 | PASS
c1 PID 1 no new privileges | 1 | 1 | PASS
c2 privileged | false | false | PASS
c2 read-only root | true | true | PASS
c2 mounts | 0 | 0 | PASS
c2 published port bindings | 0 | 0 | PASS
c2 shares host PID namespace | false | false | PASS
c2 memory (bytes) | 100663296 | 100663296 | PASS
c2 PID limit | 64 | 64 | PASS
c2 dropped capabilities | ALL | ALL | PASS
c2 PID 1 effective UID | 65534 | 65534 | PASS
c2 PID 1 effective capabilities | 0000000000000000 | 0000000000000000 | PASS
c2 PID 1 no new privileges | 1 | 1 | PASS

PASS: both services match the checked baseline controls.

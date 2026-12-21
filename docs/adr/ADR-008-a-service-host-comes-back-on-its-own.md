# ADR-008 - A service host comes back on its own

## Status

Accepted on 2026-10-09, while writing the service host's install guide.

Its acceptance test, a real power cut, passed on the service host in October
2026. On 2026-10-25,
[ADR-011](ADR-011-the-service-host-runs-without-secure-boot.md) superseded its
Secure Boot point for that host, whose firmware offers only a test platform
key and the 2011 certificates. The rest of this record stands.

On 2026-10-31,
[ADR-013](ADR-013-github-not-a-forge-at-home-for-private-code.md) put
private repositories and CI on GitHub, so the Forgejo, private repositories
and CI logs named below will not be on the service host.

On 2026-12-20, after a review of this record's trade-off: since 2026-12-04
the service host keeps copies of a project's results
([ADR-016](ADR-016-backups-stay-at-home-pulled-by-the-service-host.md)),
which can hold images derived from its dataset, and since 2026-12-18 private
notes and a repository with no remote. Data from a public dataset under an
open license, as the first project's are
([IDC guide](../guides/download-a-dataset-from-idc.md)), are not the
sensitive data that *Revisit when* names, and private files are the kind
that the trade-off already accepted. The disk stays unencrypted. A project
whose data are not public opens this record again. The rest of this record
stands.

## Context

The mini PC runs unattended. After a power cut, a kernel update or a hang, it
has to return to service with nobody at the keyboard, and keep receiving
security updates without supervision.

Facts that shape this (as of October 2026):

- A disk-encryption passphrase is typed at boot, at the keyboard.
- When a boot is interrupted, GRUB shows its menu on the next boot. Ubuntu
  changed the default wait for that case from forever to 30 seconds, so that
  headless servers come back alone.
- `unattended-upgrades` installs security updates but does not reboot by
  default, and some fixes (a kernel, for instance) need a reboot.
- Microsoft's 2011 UEFI certificate expired in June 2026. Canonical warns that
  systems without the 2023 certificate stop receiving shim security fixes, and
  that from Q4 2026 updates to stable releases may require it, with package
  management failures where it is missing.
- Several reports show the guided LVM layout leaving part of a large disk
  unallocated.

## Decision

**No disk-encryption passphrase,** because a prompt at boot keeps the host down
after every power cut.

**The firmware powers on when power returns, and GRUB keeps its 30-second
default.**

**Security updates install automatically, with a reboot at a fixed hour of the
early morning when one is needed.** This applies to service hosts only: the GPU
workstation never reboots on its own, because a reboot would cut a training
run.

**Secure Boot stays on, with the 2023 Microsoft certificates applied** before
automatic reboots are enabled.

**The root volume takes the whole volume group.**

**The acceptance test is a real power cut:** the host must power on, boot
without a keyboard and answer SSH within minutes.

**Refused: an encrypted disk unlocked by passphrase.** An unattended unlock (for
example, TPM-based) was not evaluated.

## Consequences

- The [install guide](../guides/install-ubuntu-server.md) implements each point
  and ends with the power-cut test.
- Each automatic reboot briefly takes Forgejo, ntfy and the tracker down, so the
  grace time of the host's heartbeat must cover it.

## Trade-off

A stolen mini PC exposes what it stores: private repositories, CI logs and run
metrics. It holds no images or patient data
([ADR-004](ADR-004-compute-and-always-on-services-on-separate-hosts.md)), which
is what makes this acceptable, and why that rule matters.

## Revisit when

The host starts storing sensitive data, or an unattended unlock is evaluated.

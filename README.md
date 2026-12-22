# Research Platform

Infrastructure for reproducible machine-learning research on hardware you own:
a GPU workstation, an always-on service host, and the shared services every
project consumes (remote access, notifications and liveness checks).

This repository publishes the **design** of the platform: guides, decision
records, the scripts and configuration files that the hosts install, and the
scripts that guard the repository. It never contains an **instance** of it:
no hostnames, addresses, notification topics, ping URLs or tokens. Each host
keeps those outside git.

> **Status:** early. Guides are written from official documentation, and each
> one says whether it has been run end to end on real hardware. The
> [roadmap](docs/roadmap.md) lists what holds, what is left before real work,
> and what was considered and refused.

## Hosts

| Role | What it does | Designed on |
|---|---|---|
| GPU workstation | Training and evaluation, also used at its own screen. Ubuntu Desktop by default on its own internal SSD, Windows on its own disks | Ryzen 9 7900X, 64 GB, RTX 5080 16 GB and RTX 4070 12 GB |
| Service host | Always-on services, starting with notifications | Ryzen 3 4300U, 16 GB, 512 GB SSD |

Code lives on GitHub, public and private
([ADR-006](docs/adr/ADR-006-public-repositories-on-github-private-on-forgejo.md),
[ADR-013](docs/adr/ADR-013-github-not-a-forge-at-home-for-private-code.md)),
and liveness is watched from outside, because it has to keep working when the
house loses power
([ADR-007](docs/adr/ADR-007-liveness-is-watched-from-outside.md)).

## Principles

- **Publish the design, never the instance.** Real names, addresses, topics,
  ping URLs and tokens never enter git. A guard checks every commit before it
  is made, and every push
  ([guide](docs/guides/set-up-the-instance-data-guard.md)).
- **Private by network.** Services listen on loopback and are reached only
  through Tailscale; nothing is published to the internet.
- **Outside by decision, not by default.** A third-party service is used only
  when its decision record says why it does the job better than a service at
  home, what it is trusted with, and when the job would come home.
- **Read-only before destructive.** Every step that erases, moves or rewrites is
  preceded by checks that change nothing.
- **Projects do not depend on the platform.** They reach it through
  configuration and must run without it, so anyone can reproduce their results
  on their own hardware.

## Guides

In the order they run. Each one needs only what its *Needs* column lists:
guides that do not need each other, such as Docker and the heartbeat, can go
in either order.

| Guide | Host | Needs | Status |
|---|---|---|---|
| [Install Ubuntu Server on a single-OS host](docs/guides/install-ubuntu-server.md) | Service host | Nothing | First run in October 2026, steps 1 to 11; without Secure Boot (ADR-011) |
| [Install Ubuntu Desktop on the GPU workstation](docs/guides/install-ubuntu-gpu-workstation.md) | GPU workstation | Nothing | First run on 2026-10-21, sections 1 to 20; section 22 on 2026-10-28, and section 23 by 2026-10-29 |
| [Validate the GPU workstation before it trains for real](docs/guides/validate-gpu-workstation.md) | GPU workstation | Workstation guide, sections 1 to 20 | First run on 2026-10-22, sections 1 to 9 and 11, memory stress repeated over 40 GiB; section 10 pending |
| [Download a public imaging dataset from IDC onto the workstation](docs/guides/download-a-dataset-from-idc.md) | GPU workstation | Workstation guide, sections 1 to 20; validation guide, sections 1 and 6 | First run on 2026-10-29: downloaded and verified |
| [Join the hosts and your computers with Tailscale](docs/guides/install-tailscale.md) | Both hosts and your computers | Server guide, steps 1 to 11 and 12b; workstation guide, sections 1 to 20 | First run on 2026-10-28, sections 1 to 7; the phone joined by 2026-11-04 (section 8, step 1), its SSH (steps 2 to 6) pending |
| [Install Docker on the service host](docs/guides/install-docker.md) | Service host | Server guide, steps 1 to 11; Tailscale guide, sections 1 to 6 | First run on 2026-10-30, sections 1 to 6: every check passed |
| [Watch the service host with healthchecks.io](docs/guides/watch-the-service-host-with-healthchecks.md) | Service host | Server guide, steps 1 to 11; Tailscale guide, sections 1 to 6 | First run on 2026-11-02, sections 1 to 8: every check passed |
| [Install ntfy on the service host](docs/guides/install-ntfy.md) | Service host, the phone and the workstation | Docker guide, sections 1 to 6; Tailscale guide, sections 1 to 6, and step 1 of section 8 | First run on 2026-11-04, sections 1 to 8: every check passed, with Serve moved from HTTP to TCP |
| [Operate long runs on the workstation](docs/guides/operate-long-runs.md) | GPU workstation | Validation guide, section 6; ntfy guide, sections 7 and 8; heartbeat guide, sections 1 and 2 | First run from 2026-11-25 to 2026-11-27, sections 1 to 10: every check passed, the rehearsal's cut on a run of its own |
| [Back up the results and the service host at home](docs/guides/back-up-at-home.md) | Both hosts and the phone | Server guide, steps 1 to 11; workstation guide, section 22; Tailscale guide, sections 1 to 6; heartbeat guide, sections 1 to 4; ntfy guide, sections 1 to 6; long runs guide, section 4; Docker guide, section 7 | First run from 2026-11-30 to 2026-12-21, sections 1 to 8: the service host copies the results every hour and packs its /srv every night for the workstation to pull, and the phone hears every evening how the copies went; section 9 pending |
| [Set up the instance-data guard in a clone](docs/guides/set-up-the-instance-data-guard.md) | Each computer where you commit | A clone of this repository | First run on 2026-11-01, sections 1 to 5: every check passed |

The Linux commands that the guides use, each with an example and what its
output means, are gathered in the [Linux reference](docs/linux-reference.md).

What comes next, and in what order, is in the [roadmap](docs/roadmap.md).

## Decisions

Every choice whose reason is worth keeping is a record in
[docs/adr](docs/adr/README.md), with what was refused and when to revisit it.
Decisions still open are listed there too.

## License

[MIT](LICENSE)

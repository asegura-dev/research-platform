# Back up the results and the service host at home

> **Scope:** both hosts. At the end, the service host pulls the results from
> the workstation every hour with rsnapshot, through a key that can only read
> them, and keeps 24 hourly, 7 daily and 4 weekly copies; healthchecks.io
> emails you when a day passes without a copy, and every evening ntfy tells
> your phone how the copies went. Folders that live elsewhere on the
> workstation join the copy, gathered every hour into the results' folder.
> Root packs the service host's `/srv` every night, and the workstation pulls
> the packs every hour and keeps them all. A restore is tested by predicting
> with a restored checkpoint.

> **Status:** being written with its first run, from 2026-11-30, on the
> decision of
> [ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md).
> Section 1 ran on 2026-11-30, on the thesis's data folder before any of its
> trainings. Section 2 ran on 2026-12-02: rsnapshot 1.4.5-2, with 439 GB free
> on the service host. Section 3 ran on 2026-12-02 and 2026-12-04: the five
> tries answered as they should. On that run the public key, pasted between
> quotes, carried its newline and left an empty line at the end of
> `authorized_keys`: harmless, and removed. The section now reads the key
> with `read`. Section 4 ran on 2026-12-04: the dry run counted 212 files
> and 11,768,105 bytes, and the first copy held 12 MB. Section 5 ran on
> 2026-12-04 and 2026-12-06: a copy through systemd took a second or two, the
> check `backups` came up with the copy of 2026-12-06 at 19:55, and the
> timer's first copy followed at 20:00. On that run the first copy through
> systemd came before `backups.env`, so its ping failed with two lines in the
> journal while the copy succeeded; the section now writes the file first.
> The block that turns on the timers ran first on the workstation, where the
> units do not exist, and changed nothing. From then to 2026-12-08 at 14:00,
> 8 of 43 hourly copies succeeded; the other 35 ran while the workstation was
> off, and failed after about two minutes, as they should. The first daily
> copy came on 2026-12-07 at 23:50. On 2026-12-08 a review found three
> faults, fixed the same day. Section 4's rules left out whole folders that
> also hold the records of the conversion and of nnU-Net's dataset and
> plans: they now leave out only the folders two levels inside them. Two
> levels that started together, as after a boot that missed Sunday's 23:40
> and 23:50, would fail the second on rsnapshot's lockfile, and a copy that
> ended with warnings counted as failed: the template now runs rsnapshot
> through `flock`, and takes its warnings as a success. With both installed,
> the dry run counted 230 files and 13,148,846 bytes, a copy by hand held
> 14 MB with the 12 records, and the daily rotation at 23:50 ran through
> `flock`. On that run the dry run's first line was pasted with its
> placeholders, so the dry run now takes the workstation from the
> configuration. Section 6 ran from 2026-12-09 to 2026-12-15. On 2026-12-11
> a test notice from `notify` reached the phone, and the notice's dry run
> counted 23 of 24 copies good: a reboot for an update had cut the copy of
> 04:00. On 2026-12-15 a notice through its unit reached the phone, with 16
> of 24 after a night with the workstation off, and the timer went on. Its
> first two notices reached the phone at 21:10 on 2026-12-15 and 2026-12-16:
> 16 of 24, and then 2 of 24, after a day with the workstation off. On
> that run the token's second block was skipped at first, so its check found
> neither the file nor `notify`; the terminal still held the token, and the
> block ran then. Section 7 ran on 2026-12-18: seven folders, 644 files and
> folders and 6.1 MB without their virtual environments, were gathered at
> 14:21, the service host's copy of 15:00 held them, and by 2026-12-20 at
> 07:50 the timer had gathered them 42 more times, all good. On that run the
> service host's copy was first looked at before the top of the hour, when
> `hourly.0` was still the copy of 14:00 and held no `elsewhere/`.
> Section 8 ran from 2026-12-20 to 2026-12-23: `/srv` held only ntfy's
> folder, 224 KB. The first pack, through its unit at 07:49, stopped ntfy for
> 0.36 seconds and held 17,789 bytes. The workstation's new key listed it, and
> was refused when it tried to write, to leave the folder or to run a command;
> its first pull, at 09:16, brought the same bytes, and from 11:25 to 15:25
> its timer pulled five times, all good. The timer packed at 03:30 on
> 2026-12-22 and 2026-12-23, 17,803 and 17,571 bytes. The workstation was off
> from 00:23 on the 22nd to 07:41 on the 23rd, so its next pull, at 08:25,
> brought both, with the same SHA-256 sums on both hosts; meanwhile 31 hourly
> copies of the results failed, the check `backups` emailed, and the copy of
> 08:00 worked. On that run the first read-only
> block also ran on the workstation, where `/srv` is empty, and changed
> nothing. Section 9, a restore, has not run yet.

[ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md)
keeps the copy at home. A dying disk, a folder deleted by mistake or a
reinstall cost nothing; a fire, a theft or a surge that takes the house takes
the copy too. Four things need a copy on another machine:

- **The results,** in the folder where the thesis keeps what it produces. The
  service host pulls them every hour with rsnapshot, over SSH. Each snapshot
  is a folder with the files as they were, in which a file that did not
  change is a hard link to the one before and takes no space again.
- **Folders kept elsewhere on the workstation,** such as a repository with no
  remote, or notes that git ignores. The workstation gathers them every hour
  into the results' folder, and they travel with the results.
- **The service host's `/srv`,** where its containers keep their data
  ([Docker guide](install-docker.md)). Root packs it every night into a file
  that only your user can read, and the workstation pulls the packs every
  hour.
- **Your private note,** which this guide does not copy: keep it where you
  choose, off both hosts.

A copy away from home is described in ADR-016 and not used here.

Read these first, since this guide builds on them:

- the [Ubuntu Server guide](install-ubuntu-server.md), steps 1 to 11, and
  the [workstation guide](install-ubuntu-gpu-workstation.md), section 22,
  which turns on the workstation's SSH server;
- the [Tailscale guide](install-tailscale.md), sections 1 to 6, so that the
  service host reaches the workstation by its name;
- the [heartbeat guide](watch-the-service-host-with-healthchecks.md),
  sections 1 to 4: the healthchecks.io project with its ping key,
  `/etc/research-platform`, and the service host's clone of this repository;
- the [ntfy guide](install-ntfy.md), sections 1 to 6, for section 6: ntfy
  with its users, and the phone;
- the [long-runs guide](operate-long-runs.md), section 4, for sections 7 and
  8: lingering, so that the workstation's user units run without a session;
- the [Docker guide](install-docker.md), section 7, for section 8: each
  service in its own folder of `/srv`.

Each section says which host its commands run on, and ends with a check.
Read-only commands come first.

## Where everything lives

Each arrow goes the way the data goes, with what moves it, when, and its
section. Solid arrows are copies; dotted ones are signals.

```mermaid
flowchart LR
  subgraph WS [Workstation]
    EL["Folders elsewhere,<br/>listed in gather.list"]
    RF["The results' folder,<br/>with elsewhere/"]
    BK["~/backups/service-host/<br/>every pack"]
  end
  subgraph SH [Service host]
    CP["/var/backups/workstation/<br/>24 hourly, 7 daily, 4 weekly"]
    SRV["/srv<br/>the containers' data"]
    PK["/var/backups/srv/<br/>the newest 7 packs"]
    NT["ntfy"]
  end
  HC["healthchecks.io, check backups:<br/>an email after a day<br/>without a good copy"]
  PH["Phone"]
  EL -->|"gather-for-backup, :50 (7)"| RF
  RF -->|"rsnapshot pulls, :00 (4, 5)"| CP
  CP -.->|"ping after a good copy (5)"| HC
  CP -.->|"how the day's copies went, 21:10 (6)"| NT
  NT -.-> PH
  SRV -->|"pack-srv, 3:30 (8)"| PK
  PK -->|"pull-srv pulls, :25 (8)"| BK
```

| Host | What | Where | Section |
|---|---|---|---|
| Workstation | The results, and the gathered folders in `elsewhere/` | The results' folder | 1, 7 |
| Workstation | The line that lets rsnapshot's key read the results' folder | `~/.ssh/authorized_keys` | 3 |
| Workstation | `gather-for-backup`, its two files, and its user units | `~/.local/bin/`, `~/.config/research-platform/`, `~/.config/systemd/user/` | 7 |
| Workstation | The packs of the service host's `/srv`, every one | `~/backups/service-host/` | 8 |
| Workstation | The key and the alias that pull them, and the pull's user units | `~/.ssh/pull-srv_ed25519`, `~/.ssh/config`, `~/.config/systemd/user/` | 8 |
| Service host | The copies of the results, which only root opens | `/var/backups/workstation/` | 4, 5 |
| Service host | rsnapshot's key | `/root/.ssh/rsnapshot_ed25519` | 3 |
| Service host | rsnapshot's configuration and rules | `/etc/rsnapshot-workstation.conf`, `/etc/rsnapshot-workstation.exclude` | 4 |
| Service host | The ping's URL and ntfy's token, which only root reads | `/etc/research-platform/backups.env`, `/etc/research-platform/ntfy.env` | 5, 6 |
| Service host | `notify`; the notice's script and `pack-srv` | `/usr/local/bin/`; `/usr/local/sbin/` | 6, 8 |
| Service host | The units of the copies, the notice and the packs | `/etc/systemd/system/` | 5, 6, 8 |
| Service host | The containers' data, ntfy's among them | `/srv` | 8 |
| Service host | The packs of `/srv`, the newest 7 | `/var/backups/srv/` | 8 |
| Service host | The line that lets the pull's key read the packs | `~/.ssh/authorized_keys` | 8 |
| Elsewhere | The check `backups`, and the phone subscribed to the topic `backups` | healthchecks.io, ntfy's app | 5, 6 |

## Decisions this guide depends on

| Decision | Value here | Why it matters | Record |
|---|---|---|---|
| Where the copy lives | On the service host, at home | A dying disk, a deleted folder or a reinstall are likelier than losing the house, and the copy needs no account, no bill and no new service | [ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md) |
| How the results reach it | The service host pulls them with rsnapshot over SSH | The workstation cannot touch the copies, and a restore is a file copy | [ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md) |
| The service host's key | Its own, without a passphrase. The workstation accepts it only for `rrsync -ro` in `~/data/petct-kd` | The pulls run unattended, and a stolen service host reads that folder and opens nothing else | [ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md) |
| Who runs rsnapshot | root, on the service host, with the key in `/root/.ssh` | The copies keep each file's owner and permissions, in a folder that only root opens, so your user on the service host cannot delete them by mistake | Section 3 |
| Where the copies live | `/var/backups/workstation`, with a configuration of their own, `/etc/rsnapshot-workstation.conf` | `/srv` is packed every night for the workstation, and the copies would go along; the package's own configuration, which backs up the service host's folders, stays as it came | Section 4 |
| What the copy leaves out | The data that the thesis or nnU-Net rebuilds (not their records), the laboratory's trial, `scratch/`, and `checkpoint_latest.pth` and `checkpoint_best.pth` | What it keeps added up to 13 MB on 2026-12-08; nnU-Net's raw dataset alone would add 81 GB | Section 1 |
| How often | Every hour; 24 hourly, 7 daily and 4 weekly copies | A run's results reach the copy within the hour. A pull while the workstation is off or in Windows fails, and the next one catches up | This guide |
| What runs the copies | systemd timers from this repository's `config/systemd/`: hourly at the top of each hour, daily at 23:50 and weekly on Sundays at 23:40. The package's `cron.d` stays commented out | The units are installed from a commit, like the heartbeat's; a rotation missed while the service host was off runs when it starts again, and the journal keeps every run | Section 5 |
| How a stopped copy is noticed | A check named `backups` on healthchecks.io, period 1 day and grace time 1 hour, pinged after each hourly copy that succeeds; an email when it goes down. Paused by hand when the workstation stays off for more than a day | Both hosts can be up, their checks green, while the copies fail: a line gone from `authorized_keys`, a folder moved, a new name for the workstation. A ping only after a success makes the silence mean no copy | Section 5 |
| How the copies are seen day by day | A notice every day at 21:10, on ntfy's topic `backups`: when the last good copy was made, how many of the last 24 hours' copies were good, and how many ended with warnings. None on a day when the service host is off at 21:10 | The check speaks only after a whole day without a good copy; the notice shows every evening how the copies go. One a day, not one per copy: 24 a day would go unread, and nobody would notice when they stopped | Section 6 |
| Where the notice's numbers come from | The service host's journal, where systemd writes when each hourly copy starts and how it ends | A pull that fails still rotates the copies, so the date of `hourly.0` does not say when the last good copy was made; the journal needs no file of its own | Section 6 |
| Who publishes the notice | ntfy's user `service-host`, which may only publish to `backups`, through a token that only root on the service host reads | The service host's token reads no topic and cannot publish to `runs`, and removing it leaves the workstation's alone | Section 6, [ADR-014](../adr/ADR-014-ntfy-stays-inside-the-tailnet-and-answers-only-its-users.md) |
| What lives elsewhere on the workstation | Gathered every hour at :50 into `~/data/petct-kd/elsewhere/<name>/`, without virtual environments and caches, from a list in `~/.config/research-platform/` that stays out of the repository | The key keeps reading one folder (ADR-016). The script names no project, and the list names folders of one workstation | Section 7 |
| How a gathering that fails is seen | `systemctl --user --failed` on the workstation; no email and no notice | A folder that goes missing loses nothing, since its last copy stays; a notice every hour until the list is fixed would be noise | Section 7 |
| How `/srv` is packed | By root, every night at 3:30: each service running in `/srv` stops for the seconds that `tar` takes, and starts again; a service stopped on purpose stays stopped. The newest 7 packs stay in `/var/backups/srv` | ntfy writes its SQLite files in place while it runs, and a file copied in the middle of a write can come out broken. Stopping works for any service that comes later, whatever its database, and installs nothing; SQLite's own copy would need `sqlite3`, which neither the service host nor ntfy's container has. 3:30 stays away from the 4:00 reboot | Section 8 |
| Who reads a pack | Your user alone, the owner of `/var/backups/srv`: mode 600, in a folder with mode 700 | ntfy's `user.db` holds its users and tokens. Root packs, and a key that is not root's can then pull | Section 8 |
| How the packs reach the workstation | Pulled every hour at :25 into `~/backups/service-host/`, through the SSH alias `pull-srv`, whose key the service host accepts only for `rrsync -ro` in `/var/backups/srv`. None is deleted | A copy on the service host's own disk dies with it. The workstation is often off at 3:30, so the pack arrives within its first hour on. Without `--delete`, a service host reinstalled with an empty folder of packs cannot empty the workstation's | Section 8 |
| How a pack or a pull that fails is seen | `systemctl --failed` on the service host, `systemctl --user --failed` on the workstation; no email and no notice | The packs already made stay on both hosts, and the next night or hour tries again | Section 8 |
| Your private note | Not copied by this guide; kept where you choose, off both hosts | It holds what rebuilds both hosts, so its copy must not die with them | This guide |

## 1. What the copy holds

The service host's key reads one folder, `~/data/petct-kd`, where the thesis
keeps what it produces. The copy takes everything in it except what can be
rebuilt or is temporary, so a folder that the thesis adds later reaches the
copy by itself. On 2026-11-30, before any training of the thesis:

| Left out | Size | How it comes back |
|---|---|---|
| The studies' folders in `converted/` | 145 GB | The thesis converts the studies again from `~/data/idc`, which downloads again ([IDC guide](download-a-dataset-from-idc.md)). The conversion's records stay |
| The folders of images in `nnunet/raw/` and of data in `nnunet/preprocessed/` | 81 GB and 90 GB | The thesis builds nnU-Net's dataset again, and nnU-Net preprocesses it. The dataset's records and plans stay |
| `lab/converted/`, `lab/flow/`, `lab/nnunet/` and `lab/smoke/` | 52 GB | It does not need to: it is the laboratory's trial on 31 studies, with trainings of two epochs. The laboratory's measurements, sample and benchmark are copied |
| `scratch/` | 3.9 GB | It does not need to: it holds the tries, on 2026-11-04, of the watcher that became `run-queue` |
| `checkpoint_latest.pth` and `checkpoint_best.pth`, in any folder | About 0.8 GB each, per fold | A training rewrites them as it runs, so the copies would keep a new file each time, and a pull could catch one half written. The copy keeps `checkpoint_final.pth` |

What stays added up to 13 MB before the first training: the audit, the
cohort, the partition, the diagnosis, a measurement, the records of the
conversion, of nnU-Net's dataset, of its plans and of its preprocessing,
and the laboratory's measurements, sample and benchmark. The records of the
conversion and of nnU-Net's dataset are files in the run's or the dataset's
folder, beside the folders that hold the data, so the copy leaves out only
those folders.

The trainings write to `train/`, one folder per run, with its log, its
`platform.json` and nnU-Net's results. No rule leaves it out, so it reached
the copy by itself: on 2026-12-09, two rehearsal trainings of fold 0 put
the copy at 1.65 GB, almost all of it their two `checkpoint_final.pth`, of
0.8 GB each.

`elsewhere/` holds the folders that the workstation gathers from outside
`~/data/petct-kd` (section 7): 6.1 MB on 2026-12-18. No rule leaves it out
either.

**Careful:** the images in `nnunet/raw/` must stay out. They are hard links
to the files in `converted/`: a second name for the same file, which takes
no space on the workstation. A copy that leaves the studies in `converted/`
out stores each of them in full, 81 GB. `du` counts a file once per command,
in the first folder that holds it, so `du -sh ~/data/petct-kd/*` shows
`nnunet/` at 14 MB.

On the workstation, read-only:

```bash
du -sh ~/data/petct-kd/* | sort -h                          # each folder; a file with two names counts once
du -sh ~/data/petct-kd/nnunet/raw                           # alone, it counts its images: 81G on 2026-11-30
find ~/data/petct-kd/nnunet/raw -type f -links +1 | wc -l   # files with more than one name: 974 of 1110
```

`sort -h` orders sizes such as `4K`, `12M` and `3.9G` by their units.

**Check:** each folder in `~/data/petct-kd` is in the table or among those
the copy keeps, and `raw/` alone weighs tens of gigabytes.

## 2. Install rsnapshot on the service host

Log in to the service host (`ssh <user>@<server-name>`). Read-only:

```bash
apt-cache policy rsnapshot    # Installed: (none); Candidate: 1.4.5-2, from universe
df -h /                       # the space the copies will take: 439G free on 2026-12-02
```

Then install it. This changes the system: read the list of packages before
you answer `Y`. On 2026-12-02 it brought only `liblchown-perl` with it.

```bash
sudo apt install rsnapshot
```

Installing it copies nothing. rsnapshot copies only when something calls it,
and the package's schedule, `/etc/cron.d/rsnapshot`, comes with every line
commented out; section 5 schedules the copies. After the install,
`needrestart` may list restarts it defers, such as `dbus.service` or
`unattended-upgrades.service`: they are services still using libraries from
earlier updates, not something rsnapshot changed, and the next reboot takes
care of them.

**Check:**

```bash
dpkg -s rsnapshot | grep -E '^(Status|Version)'    # Status: install ok installed; Version: 1.4.5-2
grep -v -E '^(#|$)' /etc/cron.d/rsnapshot          # nothing: no copy is scheduled
ls /etc/rsnapshot.conf                             # its configuration, for section 4
```

`grep -v -E '^(#|$)'` prints only the lines that are neither comments nor
empty.

## 3. Give the service host a key that can only read

The service host pulls the copies as root, so its key lives in `/root/.ssh`,
where only root reads it. The key has no passphrase, because the copies run
with nobody there to type one. The workstation accepts it through one line in
its `~/.ssh/authorized_keys`, with two locks:

- `command="/usr/bin/rrsync -ro …"`: whatever the service host asks for, the
  key runs rrsync, read-only, in `~/data/petct-kd`. A path that starts with
  `/` is anchored at that folder, and a path with `..` is refused.
- `restrict`: the key gets no terminal, no forwarded ports or agent, and
  nothing else that SSH could give it.

On the service host, read-only:

```bash
sudo ls -la /root/.ssh    # on 2026-12-02: only an empty authorized_keys, left by the installer
```

If the folder does not exist, `sudo install -d -m 700 /root/.ssh` creates it
for root alone. Then create the key. This creates two files: the private key,
which only root can read, and its public half.

```bash
sudo ssh-keygen -t ed25519 -N '' -C rsnapshot@service-host -f /root/.ssh/rsnapshot_ed25519
sudo ls -la /root/.ssh                                  # rsnapshot_ed25519 with -rw-------, and its .pub
sudo cut -d' ' -f1,3 /root/.ssh/rsnapshot_ed25519.pub   # ssh-ed25519 rsnapshot@service-host, without the key itself
```

`-N ''` leaves the key without a passphrase, and `-C` gives it a comment
without the service host's name.

On the workstation, read-only:

```bash
command -v rrsync                                            # /usr/bin/rrsync, from the rsync package
ssh-keygen -l -f ~/.ssh/authorized_keys | cut -d' ' -f1,3-   # the keys that log in today, one per line
stat -c '%a' ~/.ssh/authorized_keys                          # 600
[ -z "$(tail -c 1 ~/.ssh/authorized_keys)" ] && echo "ends with a newline"
```

The last line matters: in a file that does not end with a newline, the new
line would join the last key, and both would stop working.

On the service host, print the public key and copy its whole line:

```bash
sudo cat /root/.ssh/rsnapshot_ed25519.pub
```

Then add the line on the workstation. This changes `authorized_keys`. `read`
waits until you paste the line and press Enter, and drops the newline that a
copy carries:

```bash
read -r KEY
printf 'restrict,command="/usr/bin/rrsync -ro %s/data/petct-kd" %s\n' "$HOME" "$KEY" >> ~/.ssh/authorized_keys
```

**Careful:** `>>` adds the line at the end. A single `>` would replace the
file, and the keys of your computers with it.

Read it back on the workstation:

```bash
ssh-keygen -l -f ~/.ssh/authorized_keys | tail -n 1    # 256 SHA256:… rsnapshot@service-host (ED25519)
tail -n 1 ~/.ssh/authorized_keys | cut -d' ' -f1-4,6   # restrict,command="/usr/bin/rrsync -ro /home/<user>/data/petct-kd" ssh-ed25519 rsnapshot@service-host
ssh-keygen -l -f /etc/ssh/ssh_host_ed25519_key.pub     # the workstation's own identity, for the tries below
```

On the service host, `sudo ssh-keygen -l -f /root/.ssh/rsnapshot_ed25519.pub`
must print the same `SHA256:` as the first line: the line holds the same key.

Then try the key from the service host. Two names save typing:

```bash
WS=<user>@<workstation-name>
K='ssh -i /root/.ssh/rsnapshot_ed25519'
```

The first try is root's first connection to the workstation, so SSH asks
whether to trust it. Answer `yes` only if the `ED25519` fingerprint it shows
is the one the workstation printed; root keeps it in `/root/.ssh/known_hosts`.

**Check:** on the service host, each try answers as its comment says:

```bash
sudo $K $WS                                            # 1. a terminal: PTY allocation request failed …, then rrsync error: Not invoked via sshd
sudo $K $WS ls /                                       # 2. another command: rrsync error: SSH_ORIGINAL_COMMAND does not run rsync
sudo rsync -e "$K" --list-only "$WS:/"                 # 3. reading: what ~/data/petct-kd holds, the folder itself as .
sudo rsync -e "$K" --list-only "$WS:/../"              # 4. leaving the folder: rrsync error: do not use .. in arg …
sudo rsync -e "$K" /etc/os-release "$WS:/write-test"   # 5. writing: rrsync error: sending to read-only server is not allowed
```

Tries 4 and 5 end with rsync's `connection unexpectedly closed` and
`code 12`: rrsync closed the connection before anything moved. On the
workstation, `ls ~/data/petct-kd/write-test` finds nothing.

## 4. Make the first copy by hand

The copy gets a configuration of its own, `/etc/rsnapshot-workstation.conf`,
so that the package's `/etc/rsnapshot.conf`, which backs up the service
host's own `/home`, `/etc` and `/usr/local`, stays as it came. Its copies go
to `/var/backups/workstation`, outside `/srv`: the service host packs `/srv`
every night for the workstation (section 8), and the copies would go along.

On the service host. First, `sudo -v`: it asks for your password and keeps it
for some minutes, so that `sudo` does not ask in the middle of a pasted block
and take the lines that follow as the password.

```bash
sudo -v
```

The list of what the copy leaves out, one rule per line, from section 1's
table. A rule that starts with `/` is anchored at `~/data/petct-kd`; one
without it matches that name in any folder. `*` stands for any name and
never crosses a `/`, and a rule that ends with `/` matches only folders. So
`/converted/*/*/` leaves out each folder two levels inside `converted/`, one
per study, and keeps the files above them, the conversion's records; the two
rules under `nnunet/` do the same with each dataset's folders of images and
of preprocessed data. This creates the file:

```bash
sudo tee /etc/rsnapshot-workstation.exclude > /dev/null <<'EOF'
/converted/*/*/
/nnunet/raw/*/*/
/nnunet/preprocessed/*/*/
/scratch/
/lab/converted/
/lab/flow/
/lab/nnunet/
/lab/smoke/
checkpoint_latest.pth
checkpoint_best.pth
EOF
```

To change the rules later, write the file again with this block: the next
copy follows them.

The configuration. rsnapshot wants a tab between fields, so the block writes
`|` and `tr` turns each one into a tab. This creates the file; write your
user and the workstation's name in the last line first:

```bash
tr '|' '\t' <<'EOF' | sudo tee /etc/rsnapshot-workstation.conf > /dev/null
config_version|1.2
snapshot_root|/var/backups/workstation/
cmd_cp|/bin/cp
cmd_rm|/bin/rm
cmd_rsync|/usr/bin/rsync
cmd_ssh|/usr/bin/ssh
cmd_logger|/usr/bin/logger
retain|hourly|24
retain|daily|7
retain|weekly|4
verbose|2
loglevel|3
lockfile|/run/rsnapshot-workstation.pid
rsync_long_args|--delete --numeric-ids --delete-excluded
ssh_args|-i /root/.ssh/rsnapshot_ed25519
exclude_file|/etc/rsnapshot-workstation.exclude
backup|<user>@<workstation-name>:/|petct-kd/
EOF
```

- `snapshot_root`: where the copies go. rsnapshot creates the folder at the
  first copy, with mode `0700`.
- `retain`: 24 copies an hour apart, 7 a day apart and 4 a week apart. Only
  the first level, `hourly`, pulls from the workstation: `daily` takes the
  oldest `hourly`, and `weekly` the oldest `daily`, so the first daily copy
  exists after 24 hourly ones.
- `rsync_long_args`: rsnapshot's own, without `--relative`, so that what
  `~/data/petct-kd` holds lands straight in `petct-kd/`, and a rule that
  starts with `/` is anchored at that folder. On a pull, the only long
  option that rsync sends the workstation is `--numeric-ids`, which rrsync
  allows. rrsync would refuse `--delete`, but deleting happens on the
  service host's side, and the option is never sent.
- `ssh_args`: section 3's key.
- `backup`: the workstation's `/`, which rrsync turns into `~/data/petct-kd`,
  goes to `petct-kd/` inside each copy.

Read-only:

```bash
sudo rsnapshot -c /etc/rsnapshot-workstation.conf configtest   # Syntax OK
sudo rsnapshot -c /etc/rsnapshot-workstation.conf -t hourly    # prints what it would run: connects to nothing, creates nothing
```

`-t` prints a `mkdir -m 0700 -p /var/backups/workstation/`, an `rsync` with
`--exclude-from=/etc/rsnapshot-workstation.exclude` and the key, and
`/var/backups/workstation/hourly.0/petct-kd/` as its destination.

Then a dry run. It reads the workstation and copies nothing; it does not
even create `/tmp/dry-run/`. `SRC` takes the workstation from the
configuration's `backup` line, its second field between tabs, so there is
nothing to type; `K` is section 3's key:

```bash
SRC=$(awk -F'\t' '$1 == "backup" {print $2}' /etc/rsnapshot-workstation.conf)
K='ssh -i /root/.ssh/rsnapshot_ed25519'
sudo rsync -a --dry-run --stats --exclude-from=/etc/rsnapshot-workstation.exclude -e "$K" "$SRC" /tmp/dry-run/ | grep -E '^(Number of files|Total file size)'
```

On 2026-12-08 it counted 230 files and 13,148,846 bytes.

**Careful:** if `Total file size` reaches gigabytes, do not copy. A rule
failed, or a large folder appeared in `~/data/petct-kd` after section 1.

Then the first copy. This writes in `/var/backups/workstation`:

```bash
sudo rsnapshot -c /etc/rsnapshot-workstation.conf hourly; echo "exit: $?"
```

With `verbose 2`, rsnapshot prints nothing when all goes well: `exit: 0` is
its answer.

**Check:**

```bash
H=/var/backups/workstation/hourly.0/petct-kd
sudo ls -ld /var/backups/workstation             # drwx------ root root: only root opens it
sudo ls $H                                       # the kept folders, without scratch
sudo ls $H/lab $H/nnunet                         # lab: benchmark measurements sample; nnunet: its two logs, preprocessed and raw
sudo find $H/converted $H/nnunet/raw $H/nnunet/preprocessed -mindepth 2 -type d   # nothing: no folder of studies, images or preprocessed data
sudo du -sh /var/backups/workstation/hourly.0    # 14M on 2026-12-08
sudo journalctl -t rsnapshot -n 3 --no-pager     # … hourly: completed successfully
```

`find -mindepth 2 -type d` lists the folders two or more levels inside the
three it is given: the ones that the rules leave out.

## 5. Copy every hour

systemd runs the copies, from units in this repository's `config/systemd/`;
the package's `/etc/cron.d/rsnapshot` stays as it came, with every line
commented out. One template, `rsnapshot-workstation@.service`, runs
rsnapshot at the level named after its `@`, and three timers start the
levels:

- `rsnapshot-workstation-hourly.timer`, at the top of each hour, pulls from
  the workstation. A pull while the workstation is off or in Windows fails,
  and the next hour's catches up, so a missed hour is not run later.
- `rsnapshot-workstation-weekly.timer`, on Sundays at 23:40, and
  `rsnapshot-workstation-daily.timer`, every day at 23:50, only rotate the
  copies already on the service host. They run between two pulls, the larger
  level first, as rsnapshot's manual advises: the daily rotation takes the
  oldest hourly copy, so the next pull has nothing to delete. A rotation
  missed while the service host was off runs when it starts again.

The template runs rsnapshot through `flock`, so two levels never run at
once: a level that starts while another runs waits for it. Without it, the
second would fail on rsnapshot's own lockfile. Both rotations start
together after a boot that missed Sunday's 23:40 and 23:50, and then take
turns in either order; if the daily one goes first, it deletes the oldest
daily copy, which the weekly one would have kept.

After each hourly copy that succeeds, a drop-in, `ping.conf`, pings a check
named `backups` on healthchecks.io, so that its silence means that no copy
has succeeded for a day. The rotations do not ping: they succeed without
reaching the workstation. The ping's URL lives in
`/etc/research-platform/backups.env`, next to the heartbeat's, where only
root can read it. A missing file or a failed ping does not fail the copy. A
copy that ends with warnings counts as one that succeeds: rsnapshot exits
with 2 when files vanished during the pull or rsync could not read them in
full, and the template takes 2 as a success. The copy holds everything else,
and the warning stays in the journal.

On the service host, in the clone that installed the heartbeat
([heartbeat guide](watch-the-service-host-with-healthchecks.md), section 4).
Read-only:

```bash
cd ~/src/research-platform
git status --short --branch               # ## main...origin/main and nothing else: no changes of its own
systemctl list-unit-files 'rsnapshot*'    # 0 unit files listed.
```

Then bring the units. This moves the clone forward to the repository's latest
commit, and refuses anything but a fast-forward:

```bash
git pull --ff-only
ls config/systemd/ config/systemd/rsnapshot-workstation@hourly.service.d/    # the template, three timers, and ping.conf
```

Then install them, owned by root. This changes the system; run `sudo -v`
first, as in section 4. The timers stay off until the end of this section:

```bash
sudo install -m 644 config/systemd/rsnapshot-workstation@.service config/systemd/rsnapshot-workstation-hourly.timer config/systemd/rsnapshot-workstation-daily.timer config/systemd/rsnapshot-workstation-weekly.timer /etc/systemd/system/
sudo install -d -m 755 /etc/systemd/system/rsnapshot-workstation@hourly.service.d
sudo install -m 644 config/systemd/rsnapshot-workstation@hourly.service.d/ping.conf /etc/systemd/system/rsnapshot-workstation@hourly.service.d/
sudo systemctl daemon-reload
```

Read-only:

```bash
ls -l /etc/systemd/system/rsnapshot-workstation*
systemctl list-unit-files 'rsnapshot*' --no-pager
systemctl status rsnapshot-workstation@hourly.service --no-pager
```

The four units and `ping.conf` are `-rw-r--r--`, `root root`.
`list-unit-files` lists the template as `static` and the three timers as
`disabled`. The status's title ends in `rsnapshot hourly`, the level that
`%i` takes from the instance's name, and below it come `Loaded: loaded`, a
`Drop-In:` line with `ping.conf`, and `Active: inactive (dead)`: nothing has
run.

Then the check, in the dashboard at https://healthchecks.io, in the project
of `service-host` and `workstation`, whose ping key it shares
([heartbeat guide](watch-the-service-host-with-healthchecks.md), section 2):

1. In **Checks**, click **Add Check** and fill in:
   - **Name:** `backups`
   - **Slug:** `backups`
   - **Schedule:** Simple, with **Period** 1 day and **Grace Time** 1 hour.

   Then **Save**.
2. Open the new check. Under *Notification Methods*, the email integration
   with your address is on.
3. Where the page shows the check's URL, choose **slug**. The URL has the
   form `https://hc-ping.com/<ping-key>/backups`. Keep the page open.

Back on the service host, read-only:

```bash
sudo ls -l /etc/research-platform    # only heartbeat.env
```

This creates the URL's file, empty and readable only by root, and opens it:

```bash
sudo touch /etc/research-platform/backups.env
sudo chmod 600 /etc/research-platform/backups.env
sudo nano /etc/research-platform/backups.env
```

In nano, write one line: `BACKUPS_URL=`, and right after it the URL, pasted
from the check's page, with no spaces or quotes. Save with Ctrl+O and Enter,
and leave with Ctrl+X. The URL goes through the editor, not through a
command, so it does not stay in the shell's history. Read-only:

```bash
sudo stat -c '%a %U %n' /etc/research-platform/backups.env    # 600 root /etc/research-platform/backups.env
sudo sed -n 's/^BACKUPS_URL=//p' /etc/research-platform/backups.env | tr -d "[:space:]\"'" | awk -F/ '{print $3, length($4), $5}'    # hc-ping.com 22 backups
```

The second prints the URL's host, the length of its key and its slug, never
the URL itself.

Then a copy by hand, run by systemd the way the timer will run it. This
writes in `/var/backups/workstation`: the last copy becomes `hourly.1`, and
the new one `hourly.0`:

```bash
sudo systemctl start rsnapshot-workstation@hourly.service; echo "exit: $?"
```

`start` returns when the copy and its ping end, a second on 2026-12-06.
Read-only:

```bash
sudo journalctl -u rsnapshot-workstation@hourly.service -n 4 --no-pager          # Starting…, Deactivated successfully, Finished…; no line from curl
sudo journalctl -t rsnapshot -n 1 --no-pager                                     # … hourly: completed successfully
sudo du -sh /var/backups/workstation/hourly.0 /var/backups/workstation/hourly.1   # 12M and 284K on 2026-12-04
```

rsnapshot writes `completed successfully` through `logger`, which can end
before the journal ties its line to the unit: `-t rsnapshot` finds the line,
and `-u` may not. `du` counts a file once per command, and a file that did not
change between two copies is one file with two names, so `hourly.1` adds only
what changed, and its own folders. In the dashboard, `backups` turns *up*
(green), with the ping in its log; no email comes for a new check that comes
up.

Last, the timers. This makes them start with the service host at every boot,
and starts them now. Starting a timer copies nothing: it only schedules.

```bash
sudo systemctl enable --now rsnapshot-workstation-hourly.timer rsnapshot-workstation-daily.timer rsnapshot-workstation-weekly.timer
```

`enable` prints three lines, `Created symlink
/etc/systemd/system/timers.target.wants/…`. From then on:

- **A pull that fails,** while the workstation is off, in Windows or away
  from the tailnet, gives up after about two minutes and leaves
  `rsnapshot-workstation@hourly.service` in `systemctl --failed` until the
  next copy that succeeds. The check emails only after a day and an hour
  without a copy that succeeded.
- **A pull that fails still rotates the copies:** the new `hourly.0` holds
  the last good copy again, in hard links that take almost no space. So the
  24 hourly copies are the last 24 runs, not 24 different hours: after a day
  with the workstation off, nearly all of them are the same copy.
- **A reboot stops the copy that runs then.** The service host reboots at
  04:00 when an update needs it
  ([Ubuntu Server guide](install-ubuntu-server.md), step 10), and the next
  hour's copy catches up. On 2026-12-11 it rebooted a second after the copy
  of 04:00 started, and the copy of 05:00 succeeded.
- **Switching the workstation off for more than a day,** or leaving it in
  Windows that long: pause `backups` along with `workstation`, with **Pause**
  on its page. The first copy after the workstation is back resumes it. The
  day counts from the last good copy, which can come up to an hour before
  the workstation goes off: on 2026-12-15 it went off at 23:54 and came back
  23 hours later, and its good copies of 23:00 and of 00:00 two days later
  came 25 hours apart, the check's period and grace time together. No email
  came, but a few minutes more would have sent one.
- **An update to the units** comes with this repository: `git pull --ff-only`
  in the clone, then this section's three `install` lines and `daemon-reload`
  again. Then
  `systemctl show -p NeedDaemonReload rsnapshot-workstation@hourly.service`
  prints `NeedDaemonReload=no`: systemd runs what is on disk.

**Check:**

```bash
systemctl list-timers 'rsnapshot-workstation*' --no-pager --full    # the three timers and their next runs
systemctl --failed --no-pager                                       # 0 loaded units listed.
```

`list-timers` shows the hourly timer at the next top of the hour, the weekly
on Sunday at 23:40 and the daily at 23:50; without `--full`, a narrow terminal
cuts its columns short. After the next top of the hour,
`sudo journalctl -t rsnapshot -n 1 --no-pager` shows the timer's first copy,
and the check's log a second ping. The first rotations print
`… not present (yet), nothing to copy` and succeed: the first daily copy comes
after 24 hourly ones, and the first weekly after 7 daily ones.

## 6. Tell the phone every evening how the copies went

The check `backups` is the alarm, and it speaks only when a whole day passes
without a good copy. So every day at 21:10, after the copy of 21:00, the
service host also tells the phone how the copies went, through ntfy, on a
topic of its own, `backups`:

```
Last good copy: today at 21:00.
Last 24 hours: 23 of 24 copies good.
```

When some copies ended with warnings, a third line says how many. The notice
only informs: on a day when the service host is off at 21:10, none comes,
and it is not sent later.

The numbers come from the service host's journal. For each hourly copy,
systemd writes a line when it starts, with the message ID that it gives the
start of any unit, and another when it ends, with `JOB_TYPE=start` and
`JOB_RESULT=done` or `failed`; a copy that ends with warnings is `done`
(section 5). A copy stopped by a reboot never gets its `done`, so it counts
as one that was not good. The date of `hourly.0` would not do: a pull that
fails still rotates the copies (section 5), so that date changes with every
run, good or not.

Four pieces, all on the service host, in the order this section installs
them:

- in ntfy, a user for the service host, `service-host`, which may only
  publish to `backups`, and read access to `backups` for the phone's user;
- its token, in `/etc/research-platform/ntfy.env`, which only root can read;
- `notify`, the script that the workstation uses
  ([ntfy guide](install-ntfy.md), section 7), installed for the whole service
  host;
- the notice's script, `rsnapshot-workstation-notice`, with its service and
  timer from this repository's `config/systemd/`.

On the service host, read-only:

```bash
journalctl --since -24h --no-pager -o verbose UNIT=rsnapshot-workstation@hourly.service JOB_TYPE=start | grep -oE 'JOB_RESULT=\S+' | sort | uniq -c   # how the last 24 hours' copies ended
journalctl --since -24h --no-pager -o short-iso UNIT=rsnapshot-workstation@hourly.service JOB_TYPE=start JOB_RESULT=done | tail -n 1                  # the last good copy
journalctl -t rsnapshot --since -24h --no-pager -g 'with some warnings'                                                                                # the copies that ended with warnings
curl -sS -m 5 http://127.0.0.1:2586/v1/health; echo                                                                                                   # {"healthy":true}
```

The first line counts the endings: `done` for the good copies, `failed` for
the others. On 2026-12-09 it counted 18 and 7, 25 runs because the 24 hours
held a copy by hand; the 7 failed while the workstation was off. The second
line shows the last good copy, and the third `-- No entries --` when no copy
ended with warnings. The last asks ntfy, on the service host itself, whether
it is well; the notice reaches it there, at `127.0.0.1:2586`, without the
tailnet.

Then the service host's user in ntfy, in `/srv/ntfy`, as the
[ntfy guide](install-ntfy.md) made the workstation's in its section 4. This
changes ntfy's users: `service-host` gets a random password that nobody sees,
because it publishes with a token, and may only publish to `backups`; `phone`
may read it:

```bash
cd /srv/ntfy
sudo -v
sudo docker compose exec -e NTFY_PASSWORD="$(head -c 24 /dev/urandom | base64)" ntfy ntfy user add service-host
sudo docker compose exec ntfy ntfy access service-host backups wo
sudo docker compose exec ntfy ntfy access phone backups ro
sudo docker compose exec ntfy ntfy access
```

The last command lists every user:

```
user phone (role: user, tier: none)
- read-only access to topic backups
- read-only access to topic runs
user service-host (role: user, tier: none)
- write-only access to topic backups
user workstation (role: user, tier: none)
- write-only access to topic runs
user * (role: anonymous, tier: none)
- no topic-specific permissions
- no access to any (other) topics (server config)
```

`*` stands for anyone who comes without a user, and its last line says that
ntfy's configuration gives them nothing.

On the phone, subscribe to `backups` as the
[ntfy guide](install-ntfy.md), section 6, subscribed to `runs`: **+**, the
topic `backups`, **Use another server** with the same address, and instant
delivery. If the app asks for a login, it is `phone`'s.

Then the token. It goes from ntfy straight into its file, and never shows on
the screen. Still in `/srv/ntfy`, and in one terminal for the next two
blocks. The first keeps the token in a variable, `T`:

```bash
T=$(sudo docker compose exec -T ntfy ntfy token add --label=service-host service-host 2>&1 | grep -oE 'tk_[a-z0-9]+')
echo "${#T}"    # 32: the token's length, never the token
```

`-T` keeps Docker from opening a terminal for the command, which would add
characters to its output; `2>&1` takes ntfy's answer from either of its
outputs, and `grep -o` keeps only the token. `${#T}` is the length of what
`T` holds: if it is not 32, stop, and see the table at the end.

The second block writes the file, next to `backups.env`, and installs
`notify`. This creates `/etc/research-platform/ntfy.env` and
`/usr/local/bin/notify`:

```bash
sudo install -m 600 /dev/null /etc/research-platform/ntfy.env
printf 'NTFY_URL=http://127.0.0.1:2586\nNTFY_TOPIC=backups\nNTFY_TOKEN=%s\n' "$T" | sudo tee /etc/research-platform/ntfy.env > /dev/null
unset T
sudo install -m 755 ~/src/research-platform/scripts/notify.sh /usr/local/bin/notify
```

- `install -m 600 /dev/null` creates the file empty, owned by root and
  readable only by root, before the token goes in; `tee` keeps that mode
  when it writes.
- `printf` is part of bash, so the token never shows in the list of the
  service host's processes; `> /dev/null` keeps `tee` from printing it.
- `unset T` takes the token out of the terminal.

Read-only, without showing the token; `token list` prints it in full, so
`sed` hides it:

```bash
sudo stat -c '%a %U %n' /etc/research-platform/ntfy.env                  # 600 root /etc/research-platform/ntfy.env
sudo awk -F= '{print $1, length($2)}' /etc/research-platform/ntfy.env    # NTFY_URL 21, NTFY_TOPIC 7, NTFY_TOKEN 32
sudo docker compose exec ntfy ntfy token list service-host | sed -E 's/tk_[a-z0-9]+/tk_…/'   # - tk_… (service-host), never expires, …
command -v notify                                                        # /usr/local/bin/notify
```

Then a test notice. `sudo` starts the command with an environment of its
own, and `env` sets `XDG_CONFIG_HOME` in it, so that `notify` reads
`/etc/research-platform/ntfy.env`; without it, `notify` looks for its file in
a home folder. This sends a notice to the phone:

```bash
sudo env XDG_CONFIG_HOME=/etc notify "First notice from the service host."
```

The phone shows a *Notice* in `backups`, with that text.

Then the notice itself. Its script reads the journal as this section's first
block did, writes the text, and sends it with `notify`; with `--dry-run`, it
prints the text and sends nothing. Its service runs it as root with
`XDG_CONFIG_HOME=/etc`: systemd gives the service no `HOME`, so `notify`
could not look in a home folder.
Its timer starts it every day at 21:10, without `Persistent=`: a notice
missed while the service host was off is not sent when it starts again.

In the clone, as in section 5. This brings the files and installs them, owned
by root; the timer stays off:

```bash
cd ~/src/research-platform
git pull --ff-only
sudo -v
sudo install -m 755 scripts/rsnapshot-workstation-notice.sh /usr/local/sbin/rsnapshot-workstation-notice
sudo install -m 644 config/systemd/rsnapshot-workstation-notice.service config/systemd/rsnapshot-workstation-notice.timer /etc/systemd/system/
sudo systemctl daemon-reload
```

Read-only:

```bash
ls -l /usr/local/sbin/rsnapshot-workstation-notice /etc/systemd/system/rsnapshot-workstation-notice.*   # root root: the script -rwxr-xr-x, the two units -rw-r--r--
systemctl is-enabled rsnapshot-workstation-notice.timer    # disabled
sudo rsnapshot-workstation-notice --dry-run                # the text it would send, sent nowhere
```

On 2026-12-11 the dry run said `Last 24 hours: 23 of 24 copies good.`: the
service host had rebooted for an update a second after the copy of 04:00
started (section 5).

Then one notice through the unit, as the timer will send it. This sends a
notice to the phone:

```bash
sudo systemctl start rsnapshot-workstation-notice.service
journalctl -u rsnapshot-workstation-notice.service -n 3 --no-pager    # Starting…, Deactivated successfully, Finished…
```

`start` returns when the script ends, and the phone shows a *Notice* in
`backups` with the day's numbers: on 2026-12-15 at 07:48,
`Last good copy: yesterday at 23:00.` and
`Last 24 hours: 16 of 24 copies good.`, after a night with the workstation
off. A line from `notify` or `curl` in the journal means that the notice did
not leave.

Last, the timer. This makes it start with the service host at every boot,
and starts it now; it sends nothing until 21:10:

```bash
sudo systemctl enable --now rsnapshot-workstation-notice.timer
```

`enable` prints `Created symlink
/etc/systemd/system/timers.target.wants/rsnapshot-workstation-notice.timer →
…`. From then on:

- **Fewer good copies than copies started** means hours when the pull
  failed: the workstation was off, in Windows or away from the tailnet. A
  copy stopped by the reboot at 04:00 also counts as not good.
- **No notice at 21:10** means that the service host was off then, which its
  own check, `service-host`, reports by email; or that the notice failed, and
  `journalctl -u rsnapshot-workstation-notice.service` says why. The copies
  do not depend on it.
- **An update to the script or its units** comes with this repository, as in
  section 5: `git pull --ff-only` in the clone, this section's two `install`
  lines, and `daemon-reload` again.

**Check:**

```bash
systemctl list-timers 'rsnapshot-workstation*' --no-pager --full    # four timers: the notice's next run at 21:10, its LAST at -
```

`LAST` stays at `-` until the timer's first notice: one started by hand is
not the timer's. After 21:10, the phone has the day's notice in `backups`,
and `journalctl -u rsnapshot-workstation-notice.service -n 3 --no-pager`
shows its run.

## 7. Gather what lives elsewhere on the workstation

The service host's key reads one folder, `~/data/petct-kd` (section 3), and
work can also live outside it: a repository with no remote, notes that git
ignores, a download kept as a record. They reach the copy only from inside
that folder. So every hour, at ten to the hour, the workstation copies each
folder on a list into `~/data/petct-kd/elsewhere/<name>/`, and the pull at
the top of the hour takes them with the rest. The key and its folder stay as
ADR-016 decided.

The gathered copy leaves out Python's virtual environments and caches,
`.venv/`, `__pycache__/` and `.pytest_cache/`, which rebuild from the
project's own files. A repository goes with its `.git`, and so with its
history. A file deleted from a folder is deleted from its gathered copy at
the next :50, and the service host keeps it in its older copies, for as long
as they last: four weeks for the weekly ones. Section 4's rules are anchored
at the folder's root and do not reach `elsewhere/`, except the one for
`checkpoint_latest.pth` and `checkpoint_best.pth`, which holds in any folder.

Four pieces, all on the workstation:

- the script, `gather-for-backup`, installed in `~/.local/bin` like
  `run-queue`;
- its service and timer, from this repository's `config/systemd/user/`: user
  units, like the heartbeat's, which run without a session because lingering
  is on ([long-runs guide](operate-long-runs.md), section 4);
- `~/.config/research-platform/gather.env`, with one line,
  `BACKUP_FOLDER=~/data/petct-kd`: the folder that the service host copies;
- `~/.config/research-platform/gather.list`, with one line per folder: a
  short name, a tab, and the folder's path.

The last two stay out of the repository: the script names no project, and
the list names the folders of one workstation.

On the workstation, read-only, for each folder you would gather:

```bash
du -sh <folder> <folder>/.venv    # what it weighs, and how much of it the copy leaves out; the second is missing if it has none
```

On 2026-12-18, seven folders weighed more than 6 GB, nearly all of it one
repository's virtual environment. The script's dry run, below, counts what
the copy takes.

Then, in the clone. This installs the script and the two units; the timer
stays off:

```bash
cd ~/src/research-platform
install -m 755 scripts/gather-for-backup.sh ~/.local/bin/gather-for-backup
install -m 644 config/systemd/user/gather-for-backup.service config/systemd/user/gather-for-backup.timer ~/.config/systemd/user/
systemctl --user daemon-reload
```

Read-only:

```bash
cmp scripts/gather-for-backup.sh ~/.local/bin/gather-for-backup && echo same   # same
systemctl --user is-enabled gather-for-backup.timer                           # disabled
gather-for-backup --dry-run; echo "rc=$?"                                     # … no BACKUP_FOLDER in …/gather.env, and rc=1
```

The last line fails, as it should: the script is in place, and stops before
it creates anything, because `gather.env` comes next.

Then the two files. This creates them. Write your folders in place of the
placeholders, one `'<name>' '<folder>'` pair per folder, quotes included:

```bash
printf 'BACKUP_FOLDER=~/data/petct-kd\n' > ~/.config/research-platform/gather.env
printf '%s\t%s\n' \
  '<name>' '<folder>' \
  '<name>' '<folder>' \
  > ~/.config/research-platform/gather.list
```

`printf` repeats its format for each pair, so each line gets its tab. The
quotes keep `~` as it is, and the script reads it as your home folder. A
name starts with a letter or a digit, and goes on with letters, digits, `.`,
`_` or `-`: it becomes the folder `elsewhere/<name>/`. A line that starts
with `#` is a comment.

Read-only:

```bash
cat -A ~/.config/research-platform/gather.env ~/.config/research-platform/gather.list   # ^I for each tab, $ at the end of each line
gather-for-backup --dry-run; echo "rc=$?"                                               # <name>: <n> changes, from <folder>, for each line; rc=0
ls -d ~/data/petct-kd/elsewhere                                                         # No such file or directory: the dry run creates nothing
```

The dry run counts, for each folder, the files and folders that a copy would
create, update or delete. On 2026-12-18 it counted from 3 to 270 for seven
folders, 644 in all: before the first copy, every one of them.

Then one copy through the unit, as the timer will make it. This creates
`~/data/petct-kd/elsewhere`, which only you can open, and copies the folders
into it:

```bash
systemctl --user start gather-for-backup.service
```

Read-only:

```bash
systemctl --user show gather-for-backup.service -p Result,ExecMainStatus   # Result=success, ExecMainStatus=0
journalctl --user -u gather-for-backup.service -n 5 --no-pager             # Starting…, Finished…
ls -l ~/data/petct-kd/elsewhere                                            # a folder for each line of the list
du -sh ~/data/petct-kd/elsewhere                                           # 6.1M on 2026-12-18
gather-for-backup --dry-run | cut -d, -f1                                  # <name>: 0 changes, for each line
```

`start` returns when the copy ends. `ls -l` shows each folder with its
original's date, which `rsync -a` keeps, and the last dry run counts
nothing: the copy is up to date. For a repository,
`git -C ~/data/petct-kd/elsewhere/<name> log --oneline | wc -l` counts as
many commits as the original: 6 on 2026-12-18, and `git fsck` found nothing
wrong in the copy.

Last, the timer. This makes it start at every boot, and starts it now; it
copies nothing until the next :50:

```bash
systemctl --user enable --now gather-for-backup.timer
```

`enable` prints `Created symlink …/timers.target.wants/gather-for-backup.timer
→ …`. From then on:

- **Every hour at :50** the folders are gathered, ten minutes before the
  pull. After the workstation was off, `Persistent=true` gathers them as soon
  as it starts.
- **A folder that is moved, renamed or deleted** stops being gathered. The
  script says `<name>: no folder at …`, copies the others and fails, and
  `systemctl --user --failed` lists `gather-for-backup.service` until its line
  in `gather.list` is fixed. Nothing else says so: the check `backups` and the
  notice watch the service host's copies, not this. The folder's last
  gathered copy stays in `elsewhere/` and in the service host's copies.
- **A folder added** is one more line in `gather.list`, copied at the next
  :50. A line removed leaves its folder in `elsewhere/`, which the script never
  deletes, until you do.
- **An update to the script or its units** comes with this repository:
  `git pull --ff-only` in the clone, this section's two `install` lines, and
  `daemon-reload` again.

**Check:** on the workstation,

```bash
systemctl --user list-timers gather-for-backup.timer --no-pager --full   # NEXT at the next :50; LAST at - until the timer's first copy
find ~/data/petct-kd/elsewhere -mindepth 1 | wc -l                       # the files and folders gathered: 644 on 2026-12-18
```

Then on the service host, a few minutes after the next top of the hour:
before it, `hourly.0` is a copy made before the first gathering.

```bash
journalctl -u rsnapshot-workstation@hourly.service -n 3 --no-pager -o cat   # Starting…, Deactivated successfully, Finished…
sudo -v
H=/var/backups/workstation/hourly.0/petct-kd/elsewhere
sudo ls -l $H                       # the same folders as on the workstation
sudo find $H -mindepth 1 | wc -l    # the same count as on the workstation
sudo du -sh $H                      # 6.1M on 2026-12-18
```

On 2026-12-18 the service host's copy of 15:00 held the seven folders, with
644 files and folders and 6.1M. `ls` shows each folder's owner by the number
that the copy keeps (section 4's `--numeric-ids`), with your name when your
user on the service host has the same number.

## 8. Pack /srv every night and pull it to the workstation

The service host keeps its containers' data in `/srv`, one folder per service
([Docker guide](install-docker.md), section 7). For ntfy that is two SQLite
files: `user.db`, with its users, their access and their tokens, and
`cache.db`, with the last 48 hours of messages. A copy on the service host's
own disk would die with it, so the copy has two halves:

- **On the service host,** every night at 3:30, root stops each service that
  runs in `/srv`, packs the whole folder into one file, and starts them again.
  The packs go to `/var/backups/srv`, which only your user opens, and the
  newest 7 stay.
- **On the workstation,** every hour at :25, your user pulls the packs into
  `~/backups/service-host/`, with a key of its own that the service host
  accepts only to read that folder. The workstation deletes none.

On the service host, read-only:

```bash
sudo -v
sudo ls -la /srv /srv/ntfy /srv/ntfy/data   # each service's folder, and what ntfy keeps
sudo du -sh /srv/*                          # what each service weighs
df -h /srv /var/backups                     # the space left where the packs will live
```

On 2026-12-20, `/srv` held only `ntfy`, 224K: its `compose.yaml`, its
`server.yml`, and `data/`, which only root opens, with `cache.db` and
`user.db`. Both had changed minutes before, while ntfy ran, and no `-wal`
file sat beside them: ntfy writes its databases in place. A database copied in
the middle of a write can come out with part of the old and part of the new,
broken. So the packing stops the services for the seconds that it takes.

The script, `pack-srv`, runs as root from its service:

- **A service is a folder of `/srv` with a `compose.yaml`.** The script asks
  Docker which of them are running; only those stop, and start again. A
  service stopped on purpose stays stopped.
- **The pause lasts as long as `tar`.** The services start again even when
  `tar` fails or the script is stopped halfway. A notice sent to ntfy in those
  seconds does not arrive.
- **The pack is written beside the folder,** as `/var/backups/.pack-srv.…`, and
  moved into it whole, so a pull never takes half a pack. It is named after
  the day, `srv-<yyyy-mm-dd>.tar.gz`; a second pack on the same day replaces
  the first.
- **A pack belongs to the folder's owner,** your user, with mode 600:
  `user.db` holds ntfy's tokens. Inside the pack, each file keeps its own
  owner and mode, and its path starts at `srv/`.
- **The newest 7 stay;** the older ones are deleted once the new one is in
  place.
- **`--dry-run`** says what it would stop, pack and delete, and touches
  nothing.

In the clone, as in section 6. This brings the files, creates the folder of
packs for your user alone, and installs the script and its units, owned by
root; the timer stays off:

```bash
cd ~/src/research-platform
git pull --ff-only
sudo -v
sudo install -d -m 700 -o "$USER" -g "$(id -gn)" /var/backups/srv
sudo install -m 755 scripts/pack-srv.sh /usr/local/sbin/pack-srv
sudo install -m 644 config/systemd/pack-srv.service config/systemd/pack-srv.timer /etc/systemd/system/
sudo systemctl daemon-reload
```

Read-only:

```bash
ls -ld /var/backups/srv                                         # drwx------, your user
ls -l /usr/local/sbin/pack-srv /etc/systemd/system/pack-srv.*   # root root: the script -rwxr-xr-x, the two units -rw-r--r--
systemctl is-enabled pack-srv.timer                             # disabled
sudo pack-srv --dry-run                                         # what it would stop, pack and delete
```

On 2026-12-21 the dry run printed:

```text
would stop, and start again: ntfy
would pack /srv (228K) into /var/backups/srv/srv-2026-12-21.tar.gz, for <user>
would delete: nothing
```

`du` measures `/srv` itself here, so it counts 4K more than the day before.

Then one pack through the unit, as the timer will make it. This stops ntfy
for a moment, and writes the first pack:

```bash
sudo systemctl start pack-srv.service
```

Read-only:

```bash
systemctl show -p Result,ExecMainStatus pack-srv.service   # Result=success, ExecMainStatus=0
journalctl -u pack-srv.service -n 20 --no-pager -o cat     # Container ntfy Stopping, Stopped, Starting, Started, and pack-srv: packed /srv into …
ls -l /var/backups/srv                                     # srv-<today>.tar.gz, -rw------- and yours
ls -A /var/backups | grep pack-srv || echo "no temporary file"
tar -tzvf /var/backups/srv/srv-$(date +%F).tar.gz          # srv/ and what it holds, each with its owner and size
cd /srv/ntfy && sudo docker compose ps                     # Up a few seconds (healthy)
curl -s http://127.0.0.1:2586/v1/health; echo             # {"healthy":true}
```

`tar -tzvf` lists the pack and takes nothing out of it, and needs no `sudo`:
the pack is yours. On 2026-12-21 at 07:49 the unit ran in half a second. The
pack held 17,789 bytes and seven entries: `srv/`, `srv/ntfy/` with
`compose.yaml`, `server.yml` and `data/`, and in it `cache.db` and `user.db`,
all root's as on the disk. `journalctl -u pack-srv.service -o short-precise`
shows the times to the microsecond: ntfy stopped at 07:49:53.090 and started
at 07:49:53.448, a pause of 0.36 seconds, and it was healthy again five
seconds later.

Then the timer. This makes it start with the service host at every boot, and
starts it now; it packs nothing until 3:30:

```bash
sudo systemctl enable --now pack-srv.timer
systemctl list-timers --full pack-srv.timer --no-pager   # NEXT at the next 03:30; LAST at -
```

`LAST` stays at `-` until 3:30: a pack made by hand is not the timer's.

Now the workstation's half. Its key has no passphrase, because the pulls run
with nobody there to type one. The service host accepts it through one line in
your user's `~/.ssh/authorized_keys`, with the same two locks as section 3's:
`command="/usr/bin/rrsync -ro /var/backups/srv"`, which lets it only read that
folder, and `restrict`. On the workstation, an alias named `pull-srv` in
`~/.ssh/config` holds the service host's address, the key and two options:

- `IdentitiesOnly yes`: SSH offers only this key. Without it, SSH would
  offer first the keys that your agent holds, such as your own, which opens a
  full session on the service host.
- `BatchMode yes`: SSH never asks for anything, such as a passphrase or a new
  fingerprint. A question with nobody there would wait; this way the pull
  fails, and the journal says why.

The unit names only `pull-srv`, so it names no host.

On the service host, read-only:

```bash
command -v rrsync                                            # /usr/bin/rrsync, from the rsync package
ssh-keygen -l -f ~/.ssh/authorized_keys | cut -d' ' -f1,3-   # the keys that log in today, one per line
stat -c '%a' ~/.ssh/authorized_keys                          # 600
[ -z "$(tail -c 1 ~/.ssh/authorized_keys)" ] && echo "ends with a newline"
```

On the workstation, read-only:

```bash
ls -ld ~/backups 2>/dev/null || echo "no ~/backups yet"
ls ~/.ssh/pull-srv_ed25519* 2>/dev/null || echo "no pull-srv key yet"
grep -cE '^\s*Host\s+pull-srv\b' ~/.ssh/config     # 0: no alias pull-srv yet
```

Nothing that the next blocks create should exist yet. The rest of this
section runs on the workstation, in a terminal of its own: the lines that
reach the service host carry `ssh server` in them.

First the key. This creates two files: the private key, which only you can
read, and its public half:

```bash
ssh-keygen -t ed25519 -N '' -C pull-srv@workstation -f ~/.ssh/pull-srv_ed25519
ls -l ~/.ssh/pull-srv_ed25519*    # the key -rw-------, its .pub -rw-r--r--
```

Then its line on the service host. This changes the service host's
`authorized_keys`, after keeping a copy of it beside it:

```bash
ssh server 'cp -p ~/.ssh/authorized_keys ~/.ssh/authorized_keys.before-pull-srv'
{ printf 'restrict,command="/usr/bin/rrsync -ro /var/backups/srv" '; cat ~/.ssh/pull-srv_ed25519.pub; } | ssh server 'cat >> ~/.ssh/authorized_keys'
ssh server 'tail -n 1 ~/.ssh/authorized_keys | cut -d" " -f1-4,6'   # restrict,command="/usr/bin/rrsync -ro /var/backups/srv" ssh-ed25519 pull-srv@workstation
```

**Careful:** `>>` adds the line at the end. A single `>` would replace the
file, and the keys of your computers with it.

Then the alias. This adds a block at the end of `~/.ssh/config`, after
keeping a copy. It takes the address and the user from the alias `server`
([Ubuntu Server guide](install-ubuntu-server.md), step 12b), so you type
neither:

```bash
cp -p ~/.ssh/config ~/.ssh/config.before-pull-srv
H=$(ssh -G server | awk '$1 == "hostname" {print $2}')
U=$(ssh -G server | awk '$1 == "user" {print $2}')
if [ -n "$H" ] && [ -n "$U" ]; then
  printf '\nHost pull-srv\n    HostName %s\n    User %s\n    IdentityFile ~/.ssh/pull-srv_ed25519\n    IdentitiesOnly yes\n    BatchMode yes\n' "$H" "$U" >> ~/.ssh/config
else
  echo "H or U is empty: nothing written"
fi
```

`ssh -G` prints the options that SSH would use for a name, after reading
`~/.ssh/config`, and connects to nothing. Read-only:

```bash
ssh -G pull-srv | grep -E '^(identityfile|identitiesonly|batchmode) '   # the new key, yes, yes
[ "$(ssh -G pull-srv | awk '$1 == "hostname" {print $2}')" = "$H" ] && echo "same host as server"
```

Since `pull-srv` goes to the same address as `server`, the workstation
already knows the service host's fingerprint, and the first pull asks
nothing.

Then try the key. One try must work, and three must fail:

```bash
rsync --list-only pull-srv:                              # 1. reading: the folder as ., and the packs
rsync --dry-run /etc/hostname pull-srv: ; echo "rc=$?"   # 2. writing: rrsync error: sending to read-only server is not allowed, rc=12
rsync --list-only pull-srv:../ ; echo "rc=$?"            # 3. leaving the folder: rrsync error: do not use .. in arg, rc=12
ssh pull-srv true; echo "rc=$?"                          # 4. another command: rrsync error: SSH_ORIGINAL_COMMAND does not run rsync, rc=1
```

On 2026-12-21 at 08:40 the first try listed the pack, and the other three were
refused as their comments say.

Then the folder and the units. rsync creates only the last folder of where it
copies to, so `install -d` creates `~/backups` with `service-host` in it, both
for you alone: the packs hold ntfy's tokens. This also installs the two units,
and pulls once; the timer stays off:

```bash
cd ~/src/research-platform
install -d -m 700 ~/backups ~/backups/service-host
install -m 644 config/systemd/user/pull-srv.service config/systemd/user/pull-srv.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user start pull-srv.service
```

Read-only:

```bash
systemctl --user show -p Result,ExecMainStatus pull-srv.service   # Result=success, ExecMainStatus=0
ls -ld ~/backups ~/backups/service-host                           # drwx------, both
ls -l ~/backups/service-host                                      # the packs, -rw-------, with the service host's sizes and dates
cd ~/backups/service-host && sha256sum srv-*.tar.gz               # one sum per pack
ssh server 'cd /var/backups/srv && sha256sum srv-*.tar.gz'        # the same sum for each pack that both hosts hold
```

`rsync -a` keeps each pack's date, and the folder's: `service-host/` shows the
time of the service host's last pack. On 2026-12-21 at 09:16 the pull took two
seconds, and the pack had the same sum on both hosts.

Last, the timer. This makes it start at every boot, and starts it now; it
pulls nothing until the next :25:

```bash
systemctl --user enable --now pull-srv.timer
```

`enable` prints `Created symlink …/timers.target.wants/pull-srv.timer → …`.
From then on:

- **Every hour at :25** the workstation pulls, so a pack made at 3:30 arrives
  within the first hour that it is on. The timer has no `Persistent=`: right
  after a boot the network may not be up yet, and the next :25 comes soon
  enough. A pull with nothing new takes two to four seconds.
- **The workstation keeps every pack.** The service host deletes its oldest
  past 7; the workstation's unit has no `--delete`, so a service host
  reinstalled with an empty folder of packs cannot empty
  `~/backups/service-host/`. At 18 KB a pack, a year takes under 7 MB; old
  packs leave it only when you delete them.
- **A pack or a pull that fails** shows in `systemctl --failed` on the service
  host, or `systemctl --user --failed` on the workstation, and its journal
  says why. Nothing else says so: the check `backups` and the notice watch the
  copies of the results. The packs already made stay on both hosts, and the
  next night or hour tries again.
- **A power cut in the seconds of the pause** would leave a service stopped
  after the service host starts again: `restart: unless-stopped` does not
  start a container that was stopped by hand. 3:30 keeps the pause away from
  the 4:00 reboot that an update can ask for (section 5).
- **An update to the script or its units** comes with this repository: on the
  service host, `git pull --ff-only` in the clone, this section's two
  `install` lines for the script and its units, and `daemon-reload`; on the
  workstation, the `install` line for the units and
  `systemctl --user daemon-reload`.
- **A restore of a pack** has not been tried.

**Check:** on the workstation,

```bash
systemctl --user list-timers --full pull-srv.timer --no-pager   # NEXT at the next :25; LAST at the last :25
ls -l ~/backups/service-host                                    # a pack for each night since the first
```

Then on the service host, the morning after the first night:

```bash
systemctl list-timers --full pack-srv.timer --no-pager   # LAST at 03:30 today
ls -l /var/backups/srv                                   # a pack for each night, 7 at most
```

## If something goes wrong

Find what you see and do what the last column says. If that does not fix it,
stop there and write down what you saw.

| Section | What you see | What to do |
|---|---|---|
| 3 | `tail -n 1 ~/.ssh/authorized_keys \| cut …` prints an empty line | The key carried its newline into the file, which left an empty line at its end. sshd skips empty lines, so nothing broke; `sed -i '${/^$/d}' ~/.ssh/authorized_keys` removes the last line if it is empty |
| 3 | `ssh-keygen: /root/.ssh/rsnapshot_ed25519.pub: No such file or directory` | The command ran on the workstation: the key lives on the service host |
| 3 | `` -bash: syntax error near unexpected token `newline' `` after `WS=<user>@<workstation-name>` | The line went in with its placeholders: bash reads `<` and `>` as redirections and refuses the line, and `WS` stays empty, so a try that uses it fails, rsync's with `ssh: Could not resolve hostname :`. Write the line again with your user and the workstation's name in place of `<user>` and `<workstation-name>`, angle brackets included |
| 4 | `configtest` reports an error on a line of `/etc/rsnapshot-workstation.conf` | rsnapshot wants a tab between fields, and spaces break the line: write the file again with section 4's `tr` block |
| 4 | The dry run's `Total file size` reaches gigabytes | Do not copy. On the workstation, `du -sh ~/data/petct-kd/* \| sort -h` shows which folder grew; section 1 decides whether it leaves the copy, and its rule goes in `/etc/rsnapshot-workstation.exclude` |
| 5 | `Failed to enable unit: Unit file rsnapshot-workstation-hourly.timer does not exist.` | The block ran on the workstation: the units live on the service host. Log in to it, and run the block there |
| 5 | The unit's journal shows `Referenced but unset environment variable evaluates to an empty string: BACKUPS_URL` and `curl: (3) URL rejected: Malformed input to a URL function` | `/etc/research-platform/backups.env` is missing, or its line does not begin with `BACKUPS_URL=`. The copy succeeded, but the check heard nothing: write the file as section 5 says |
| 5 | The unit's journal shows `curl: (22) The requested URL returned error: 404` | healthchecks.io has no check with that key and slug: the slug at the end must be `backups`. Copy the URL from the check's page, with **slug** chosen, into the file again |
| 5 | `systemctl --failed` lists `rsnapshot-workstation@hourly.service`, and `sudo journalctl -t rsnapshot` says `ERROR: /usr/bin/rsync returned 255 while processing <user>@<workstation-name>:/`, about two minutes after the hour | The pull could not reach the workstation: it was off, in Windows or out of the tailnet. Nothing to do; the next copy catches up. If the workstation was on and in Ubuntu, run section 3's third try by hand: it shows what SSH answers |
| 6 | The read-only lines after the token print `stat: cannot statx '/etc/research-platform/ntfy.env': No such file or directory`, and the test notice says `env: ‘notify’: No such file or directory` | The token's second block did not run. In the same terminal, `echo "${#T}"` prints 32 if `T` still holds the token: run the second block, then the read-only lines again. If it prints 0, see the next row |
| 6 | `echo "${#T}"` prints 0 | `T` holds no token: the terminal was closed, or ntfy's answer had none. In `/srv/ntfy`, `sudo docker compose exec ntfy ntfy token list service-host \| sed -E 's/tk_[a-z0-9]+/tk_…/'` shows whether ntfy made one. With one in the list, `T=$(sudo docker compose exec -T ntfy ntfy token list service-host 2>&1 \| grep -oE 'tk_[a-z0-9]+')` takes it again without printing it; with none, run the first block again. Then the second block |
| 6 | `notify: NTFY_URL, NTFY_TOPIC and NTFY_TOKEN must be set in …/.config/research-platform/ntfy.env` | `notify` ran without `XDG_CONFIG_HOME=/etc`, so it looked for its file in a home folder. Run it as section 6 does, through `sudo env XDG_CONFIG_HOME=/etc`, or through the unit |
| 7 | `gather-for-backup: no BACKUP_FOLDER in …/gather.env` | Expected right after the install, before the two files. Later, the file is missing, or its line does not begin with `BACKUP_FOLDER=`: write it again as section 7 does |
| 7 | `gather-for-backup: <name>: no folder at …` | The folder was moved, renamed or deleted; its last copy stays in `elsewhere/<name>/` and in the service host's copies. Write its new path in its line of `gather.list`, or delete the line. The next :50 runs without the error |
| 7 | `gather-for-backup: bad or repeated name: …` | The line's name breaks the rule in section 7, another line uses it, or the line has no tab, as when a placeholder or spaces went in. `cat -A ~/.config/research-platform/gather.list` shows each tab as `^I`: write the line again |
| 7 | `Unit gather-for-backup.service not found.` | The command ran on the service host: the script and its units live on the workstation |
| 7 | On the service host, `ls: cannot access '/var/backups/workstation/hourly.0/petct-kd/elsewhere': No such file or directory` | `hourly.0` is the copy of the last top of the hour, made before the first gathering. Wait for the next copy, a few minutes past the hour, and look again |
| 8 | `ls: cannot access '/srv/ntfy': No such file or directory`, and `du: cannot access '/srv/*'` | The block ran on the workstation, where `/srv` is empty: the services live on the service host. Nothing changed; log in to the service host and run it there |
| 8 | `systemctl --failed` lists `pack-srv.service`, and its journal says `pack-srv: could not start ntfy again` | The pack was written, but ntfy stayed stopped. In `/srv/ntfy`, `sudo docker compose start` starts it, and `sudo docker compose logs --tail 50` shows why it did not |
| 8 | After a power cut, no notice reaches the phone, and in `/srv/ntfy`, `sudo docker compose ps` lists nothing | The power went while `pack-srv` had ntfy stopped, and Docker leaves a container stopped by hand as it was. `sudo docker compose start` in `/srv/ntfy` starts it |
| 8 | `rsync: [Receiver] mkdir "…/backups/service-host" failed: No such file or directory (2)`, on the workstation | `~/backups` is missing, and rsync creates only the last folder of where it copies to. Run section 8's `install -d -m 700 ~/backups ~/backups/service-host` |
| 8 | The pull's journal says `Host key verification failed.` | The workstation does not know the service host's fingerprint at the address in `pull-srv`, or it changed, as after a reinstall, and `BatchMode` lets SSH ask nothing. `ssh server` once shows what SSH says; compare the fingerprint with your note. The next :25 pulls |
| 8 | `Permission denied (publickey).` from a pull or a try | The service host does not accept the key: its line in `authorized_keys` is missing or broken. `ssh server 'grep -c pull-srv@workstation ~/.ssh/authorized_keys'` prints 1 when it is there; with 0, add it again as section 8 does |

## References

- [ADR-016](../adr/ADR-016-backups-stay-at-home-pulled-by-the-service-host.md):
  why the copy stays at home, is pulled by the service host, and goes through
  a key that can only read.
- GNU coreutils manual, *du invocation*: a file with several hard links is
  counted once, unless `--count-links` is given.
- nnU-Net 2.8.1, `nnUNetTrainer.save_checkpoint`: `torch.save` writes over
  the checkpoint in place (read on 2026-11-27).
- Ubuntu 24.04's `rsnapshot` package, 1.4.5-2, from universe: its
  `/etc/cron.d/rsnapshot` ships with every line commented out (installed on
  2026-12-02).
- rrsync, from Ubuntu 24.04's `rsync` package (read on 2026-12-04): a path
  that starts with `/` is anchored at its folder, a path with `..` is
  refused, and `-ro` refuses a client that sends.
- OpenSSH, `sshd(8)`, *AUTHORIZED_KEYS FILE FORMAT*: the `command=` and
  `restrict` options.
- rsnapshot 1.4.5, from Ubuntu 24.04's package, and its `README.Debian`
  (read on 2026-12-04): its configuration wants a tab between fields; it
  creates `snapshot_root` with mode `0700`; the first `retain` level is the
  one that pulls, and each level below takes the oldest copy of the one
  above, or prints `… not present (yet), nothing to copy` and succeeds while
  there is none; its manual advises running the larger levels a bit before
  the lower ones; with `verbose 2` it prints nothing on success, and it logs
  as `rsnapshot`. The package's `/etc/rsnapshot.conf` backs up `/home`,
  `/etc` and `/usr/local` to `/var/cache/rsnapshot`. Its source (read on
  2026-12-08): rsync's codes 23 and 24 are warnings, which end the run with
  2; a lockfile whose process still runs ends it with 1; and each level
  below the first deletes its oldest copy before it takes the oldest copy of
  the one above.
- rsync 3.2.8, `rsync(1)`, *FILTER RULES*: a pattern that starts with `/` is
  anchored at the transfer's root, `*` matches any part of a name but stops
  at `/`, and a pattern that ends with `/` matches only folders.
- util-linux 2.39.3, `flock(1)`, from Ubuntu 24.04: with a command, it waits
  for the lock, passes the command its arguments as they are, and ends with
  the command's exit status (tried on 2026-12-08).
- rsync 3.2.8, from Ubuntu 24.04's package: on a pull, the command it sends
  the workstation carries `--numeric-ids` and no `--delete` option (seen on
  2026-12-04, through a stand-in for `ssh`).
- rsync 3.2.8, `rsync(1)`: `--delete` deletes from the destination what is
  gone from the source, but not what an exclude rule leaves out;
  `--itemize-changes` prints a line for each change; exit status 24 is
  *Partial transfer due to vanished source files*. With `--dry-run` it also
  prints `created directory` for a destination folder that it would create,
  and creates nothing (seen on 2026-12-18).
- systemd 255, from Ubuntu 24.04: `systemd.timer(5)` (`OnCalendar=`;
  `Persistent=`, which runs at once, when the timer starts, a time missed
  while it was off; `Unit=`), `systemd.service(5)` (`start` returns when a
  `oneshot` service's run ends; `ExecStartPost=` runs only after `ExecStart=`
  succeeds, and a leading `-` lets a command fail; an exit status in
  `SuccessExitStatus=` counts as a success, and `ExecStartPost=` runs after
  it, tried on 2026-12-08 with a transient unit; `${VAR}` becomes one
  argument, empty when the variable is unset, which the journal notes as
  `Referenced but unset environment variable evaluates to an empty string`,
  seen on 2026-12-04) and `systemd.exec(5)` (an `EnvironmentFile=` with a
  leading `-` may be missing).
- systemd 255, from Ubuntu 24.04: `systemd.journal-fields(7)` (`JOB_TYPE=`
  and `JOB_RESULT=`, a unit's job and how it ended; `MESSAGE_ID=`, the kind
  of message) and `journalctl(1)` (matches on different fields must all
  hold). `journalctl --list-catalog 7d4958e842da4a758f6c1cdc7b36dcc5` prints
  `A start job for unit @UNIT@ has begun execution`. A reboot that stops a
  running copy writes `JOB_TYPE=stop` with `JOB_RESULT=done` (seen on
  2026-12-11).
- ntfy, *Configuring the ntfy server* (access control: users, their access
  to each topic, and tokens): https://docs.ntfy.sh/config/
- sudo 1.9.15p5, from Ubuntu 24.04, `sudoers(5)`: `env_reset`, on by
  default, runs the command in a small environment of its own, with `HOME`
  set to the target user's.
- healthchecks.io, *Configuring checks* (period, grace time, pausing):
  https://healthchecks.io/docs/configuring_checks/
- healthchecks.io's source, where a ping resumes a paused check unless it has
  `manual_resume` (`Check.ping` in `hc/api/models.py`):
  https://github.com/healthchecks/healthchecks/blob/master/hc/api/models.py
- SQLite, *How To Corrupt An SQLite Database File*, section 1.2, *Backup or
  restore while a transaction is active*: a copy made in the middle of a
  transaction can hold some old and some new content:
  https://www.sqlite.org/howtocorrupt.html
- Docker, *Start containers automatically*: `unless-stopped` does not restart
  a container that was stopped, even when the daemon starts again:
  https://docs.docker.com/engine/containers/start-containers-automatically/
- Docker Compose, `docker compose ps` (`-q` prints only the containers' IDs,
  `--status` keeps those in one state):
  https://docs.docker.com/reference/cli/docker/compose/ps/
- GNU tar 1.35, from Ubuntu 24.04, `tar(1)`: `-C` changes to a folder before
  packing, so the names in the pack start there; a pack keeps each file's
  owner and mode, and `-tv` lists them without taking anything out.
- OpenSSH 9.6, from Ubuntu 24.04: `ssh_config(5)` (`IdentitiesOnly`, which
  offers only the configured keys, even when an agent holds more;
  `BatchMode`, which disables every question) and `ssh(1)` (`-G` prints the
  options for a name after reading the configuration, and connects to
  nothing).
- rsync 3.2.8, from Ubuntu 24.04's package: without `--mkpath`, it creates
  only the last folder of the destination, and ends with `mkdir … failed` and
  code 11 when the one above it is missing (seen on 2026-12-21).

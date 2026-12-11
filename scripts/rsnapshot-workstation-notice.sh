#!/bin/bash
# Tells the phone, once a day, how the workstation's backups went: when the
# last good copy was made, and how many of the last 24 hours' copies were
# good. It only informs: the alarm is the backups check on healthchecks.io,
# which emails when a day passes without a good copy
# (docs/guides/back-up-at-home.md, ADR-016).
#
#   rsnapshot-workstation-notice            count, then send through notify
#   rsnapshot-workstation-notice --dry-run  count, print the text, send nothing
#
# Runs as root from rsnapshot-workstation-notice.service, whose
# XDG_CONFIG_HOME=/etc makes notify read /etc/research-platform/ntfy.env. It
# only reads the journal. The text carries hours and counts, never a path or a
# name (ADR-007).

set -u
export LC_ALL=C   # English names of days and months, whatever the locale

UNIT=rsnapshot-workstation@hourly.service
# The ID that systemd gives to the line "Starting <unit>…" of every unit.
STARTING=7d4958e842da4a758f6c1cdc7b36dcc5

mode=${1:-}
case "$mode" in
    ""|--dry-run) ;;
    *) echo "usage: rsnapshot-workstation-notice [--dry-run]" >&2; exit 2 ;;
esac

# systemd writes a line when each copy starts, and another when it ends, with
# JOB_TYPE=start and JOB_RESULT=done if the copy succeeded (one with warnings
# included). A copy cut short by a reboot has only the first line, so it
# counts as a copy that was not good. JOB_TYPE=start matters: on that reboot,
# systemd stops the copy and writes JOB_TYPE=stop with JOB_RESULT=done.
started=$(journalctl -q --no-pager --since -24h -o cat UNIT="$UNIT" MESSAGE_ID="$STARTING" | wc -l)
good=$(journalctl -q --no-pager --since -24h -o cat UNIT="$UNIT" JOB_TYPE=start JOB_RESULT=done | wc -l)
# A copy that started just before the 24 hours and ended inside them.
[ "$good" -gt "$started" ] && started=$good

# rsnapshot says so when a copy ends with warnings: files that vanished during
# the pull, or that rsync could not read in full.
warned=$(journalctl -q --no-pager --since -24h -o cat -t rsnapshot | grep -c 'hourly: completed, but with some warnings')

# The last good copy, however old: the time of its line, in seconds.
last=$(journalctl -q --no-pager -n 1 -o short-unix UNIT="$UNIT" JOB_TYPE=start JOB_RESULT=done | cut -d' ' -f1 | cut -d. -f1)
if [ -z "$last" ]; then
    when="none in the journal"
else
    case $(date -d "@$last" +%F) in
        "$(date +%F)")              when="today at $(date -d "@$last" +%H:%M)" ;;
        "$(date -d yesterday +%F)") when="yesterday at $(date -d "@$last" +%H:%M)" ;;
        *)                          when=$(date -d "@$last" '+%a %-d %b at %H:%M') ;;
    esac
fi

text="Last good copy: $when."
if [ "$started" -eq 0 ]; then
    text+=$'\n'"Last 24 hours: no copy started."
else
    text+=$'\n'"Last 24 hours: $good of $started copies good."
fi
if [ "$warned" -gt 0 ]; then
    text+=$'\n'"$warned of them ended with warnings."
fi

if [ "$mode" = --dry-run ]; then
    printf '%s\n' "$text"
    exit 0
fi
notify "$text"

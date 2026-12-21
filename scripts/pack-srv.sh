#!/bin/bash
# Packs the service host's /srv, where its containers keep their data, into
# one file a night that the workstation pulls (docs/guides/back-up-at-home.md,
# ADR-016). A file packed while it changes, such as a database in the middle
# of a write, can come out broken: every service that is running stops for
# the seconds that the packing takes, and starts again even if the packing
# fails. A service stopped on purpose stays stopped.
#
#   pack-srv            stop, pack, start again, and keep the newest 7 packs
#   pack-srv --dry-run  say what it would stop, write and delete; touch nothing
#
# Runs as root from pack-srv.service. A service is a folder of /srv with a
# compose.yaml (docs/guides/install-docker.md, section 7). The packs go to
# /var/backups/srv, a folder made once by hand. Each pack belongs to that
# folder's owner, the user whose key the workstation pulls with, and only they
# can read it: a service's data can hold its users and tokens.

set -u
set -o pipefail
shopt -s nullglob

SRV=/srv
PACKS=/var/backups/srv
KEEP=7

mode=${1:-}
case "$mode" in
    ""|--dry-run) ;;
    *) echo "usage: pack-srv [--dry-run]" >&2; exit 2 ;;
esac

if [ ! -d "$PACKS" ]; then
    echo "pack-srv: no folder $PACKS" >&2
    exit 1
fi
owner=$(stat -c %U "$PACKS") || exit 1
today=$PACKS/srv-$(date +%F).tar.gz

# docker compose, run from a service's folder, as the Docker guide runs it.
compose() {
    local dir=$1
    shift
    (cd "$dir" && docker compose "$@")
}

# The services running now: only these stop, and start again.
running=()
for dir in "$SRV"/*/; do
    dir=${dir%/}
    [ -f "$dir/compose.yaml" ] || continue
    if ! ids=$(compose "$dir" ps -q --status running); then
        echo "pack-srv: cannot ask docker about $dir" >&2
        exit 1
    fi
    [ -n "$ids" ] && running+=("$dir")
done

# The packs to delete once today's is written: all but the newest KEEP. Their
# names carry the date, so their order by name is their order in time.
to_delete() {
    local packs=("$PACKS"/srv-*.tar.gz) p i have=0
    for p in "${packs[@]}"; do
        [ "$p" = "$today" ] && have=1
    done
    [ "$have" = 1 ] || packs+=("$today")
    for ((i = 0; i < ${#packs[@]} - KEEP; i++)); do
        printf '%s\n' "${packs[i]}"
    done
}

if [ "$mode" = --dry-run ]; then
    if [ "${#running[@]}" -eq 0 ]; then
        echo "would stop: nothing, no service is running"
    else
        echo "would stop, and start again: ${running[*]##*/}"
    fi
    echo "would pack $SRV ($(du -sh "$SRV" | cut -f1)) into $today, for $owner"
    mapfile -t old < <(to_delete)
    if [ "${#old[@]}" -eq 0 ]; then
        echo "would delete: nothing"
    else
        printf 'would delete: %s\n' "${old[@]}"
    fi
    exit 0
fi

# The pack is written next to the folder, not in it, and moved in once it is
# whole: the workstation never pulls half a pack.
tmp=$(mktemp "${PACKS%/*}/.pack-srv.XXXXXX") || exit 1
stopped=()
failed=0

start_again() {
    local dir
    for dir in "${stopped[@]}"; do
        if ! compose "$dir" start; then
            echo "pack-srv: could not start ${dir##*/} again" >&2
            failed=1
        fi
    done
    stopped=()
}
# Whatever ends the script, the services it stopped start again.
trap 'start_again; rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

for dir in "${running[@]}"; do
    # Noted before the stop: a stop that fails halfway still gets its start.
    stopped+=("$dir")
    if ! compose "$dir" stop; then
        echo "pack-srv: could not stop ${dir##*/}" >&2
        exit 1
    fi
done

tar -C / -czf "$tmp" "${SRV#/}"
rc=$?
start_again
if [ "$rc" -ne 0 ]; then
    echo "pack-srv: tar ended with $rc; no pack written, the older ones stay" >&2
    exit 1
fi

chown "$owner": "$tmp" && chmod 600 "$tmp" && mv -f "$tmp" "$today" || exit 1

mapfile -t old < <(to_delete)
for p in "${old[@]}"; do
    rm -f -- "$p" || failed=1
done
echo "pack-srv: packed $SRV into $today, $(stat -c %s "$today") bytes; deleted ${#old[@]} older packs"
exit "$failed"

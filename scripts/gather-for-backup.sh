#!/bin/bash
# Copies folders that live outside the folder the service host backs up into
# that folder's elsewhere/, so that the hourly pull, which can read only that
# folder, takes them too (docs/guides/back-up-at-home.md, ADR-016). A file
# deleted from a folder is deleted from its copy here; the service host keeps
# it in its older snapshots.
#
#   gather-for-backup            copy every folder on the list
#   gather-for-backup --dry-run  count what each copy would change, copy nothing
#
# Its configuration stays out of the repo, in ~/.config/research-platform/:
#   gather.env   a line BACKUP_FOLDER=..., the folder the service host backs up
#   gather.list  a line per folder to copy: a short name, a tab, and its path
# A leading ~ in a path means the home folder. In the list, empty lines and
# lines that start with # are skipped. Each folder goes to elsewhere/<name>/,
# without Python's virtual environments and caches, which can be rebuilt. A
# folder that is missing is reported and skipped, and its last copy stays; the
# script ends with an error once the other folders are copied.

set -u
set -o pipefail

CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}/research-platform
LIST=$CONFIG/gather.list
OPTS=(-a --delete --exclude=.venv/ --exclude=__pycache__/ --exclude=.pytest_cache/)

mode=${1:-}
case "$mode" in
    ""|--dry-run) ;;
    *) echo "usage: gather-for-backup [--dry-run]" >&2; exit 2 ;;
esac

# The path holds no quotes, and no spaces at its end: whatever of them the
# editor left goes.
folder=$(sed -n 's/^BACKUP_FOLDER=//p' "$CONFIG/gather.env" 2>/dev/null | head -n 1 |
         sed "s/[\"']//g; s/[[:space:]]*\$//")
folder=${folder/#\~/$HOME}
if [ -z "$folder" ]; then
    echo "gather-for-backup: no BACKUP_FOLDER in $CONFIG/gather.env" >&2
    exit 1
fi
if [ ! -d "$folder" ]; then
    echo "gather-for-backup: BACKUP_FOLDER is not a folder: $folder" >&2
    exit 1
fi
if [ ! -r "$LIST" ]; then
    echo "gather-for-backup: cannot read $LIST" >&2
    exit 1
fi

DEST=$folder/elsewhere
if [ "$mode" != --dry-run ] && [ ! -d "$DEST" ]; then
    mkdir -m 700 "$DEST" || exit 1
fi

failed=0
declare -A seen
while IFS=$'\t' read -r -u 3 name src; do
    case "$name" in ""|"#"*) continue ;; esac
    # rsync empties elsewhere/<name>/ to match its folder: the name must be
    # one plain name, and only one line may use it.
    if ! [[ "$name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || [ -n "${seen[$name]:-}" ]; then
        echo "gather-for-backup: bad or repeated name: $name" >&2
        failed=1
        continue
    fi
    seen[$name]=1
    src=${src/#\~/$HOME}
    if [ ! -d "$src" ]; then
        echo "gather-for-backup: $name: no folder at ${src:-(no path)}" >&2
        failed=1
        continue
    fi

    if [ "$mode" = --dry-run ]; then
        # One line per file or folder to create, update or delete. rsync also
        # says which folders it would create, and those lines are not counted.
        if n=$(rsync "${OPTS[@]}" --dry-run --itemize-changes "$src/" "$DEST/$name/" |
               awk '!/^created directory /{n++} END{print n+0}'); then
            echo "$name: $n changes, from $src"
        else
            failed=1
        fi
    else
        rsync "${OPTS[@]}" "$src/" "$DEST/$name/"
        rc=$?
        # 24: a file vanished while it was copied, and the next hour copies
        # the folder again.
        if [ "$rc" -ne 0 ] && [ "$rc" -ne 24 ]; then
            failed=1
        fi
    fi
done 3< "$LIST"
exit "$failed"

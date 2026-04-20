#!/bin/bash
# Apply local theloop-only patches to a fresh lineage23/ tree after repo sync.
# Idempotent: skips patches whose Change-Id is already on HEAD.
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
LOS_ROOT="${1:-$HOME/lineage23}"

if [ ! -d "$LOS_ROOT" ]; then
    echo "ERROR: LineageOS tree not found at $LOS_ROOT"
    echo "Usage: $0 [path/to/lineage23]"
    exit 1
fi

# Each subdirectory = target project (path relative to LOS root)
# Translate underscore -> slash convention
declare -A PROJECT_MAP=(
    [frameworks_base]="frameworks/base"
)

applied=0
skipped=0
failed=0
for dir in "$REPO_DIR"/*/; do
    name=$(basename "$dir")
    proj="${PROJECT_MAP[$name]:-}"
    if [ -z "$proj" ]; then
        echo "skip: no mapping for $name"
        continue
    fi
    target="$LOS_ROOT/$proj"
    if [ ! -d "$target/.git" ] && [ ! -f "$target/.git" ]; then
        echo "skip: $proj not cloned"
        continue
    fi
    echo "== $proj =="
    cd "$target"
    for patch in "$dir"*.patch; do
        [ -f "$patch" ] || continue
        subj=$(head -1 "$patch" | sed 's/^From [a-f0-9]* //; s/^Subject: //')
        cid=$(grep -m1 '^Change-Id:' "$patch" | awk '{print $2}' || true)

        if [ -n "$cid" ] && git log --grep "^Change-Id: $cid$" -1 --format=%H | grep -q .; then
            echo "  skip (already applied): $(basename "$patch")"
            skipped=$((skipped+1))
            continue
        fi

        if git am --3way --keep-cr < "$patch" >/dev/null 2>&1; then
            echo "  applied: $(basename "$patch")"
            applied=$((applied+1))
        else
            git am --abort 2>/dev/null || true
            echo "  FAILED: $(basename "$patch")"
            failed=$((failed+1))
        fi
    done
done

echo
echo "Summary: applied=$applied  skipped=$skipped  failed=$failed"
exit $failed

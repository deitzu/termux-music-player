#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
source <(sed '$d' "$SCRIPT_DIR/../music.sh")

# Larger than the per-argument limit on common Linux configurations.
large_lyrics="$(printf '%*s' 140000 '' | tr ' ' x)"
existing='[{"id":1,"syncedLyrics":"existing"}]'
incoming='[{"id":1,"syncedLyrics":"duplicate"},{"id":2,"syncedLyrics":"'
incoming+="$large_lyrics"
incoming+='"}]'

merged="$(
    printf '%s\n%s\n' "$existing" "$incoming" |
        merge_lrclib_results
)"

printf '%s' "$merged" | jq -e '
    length == 2
    and .[0].id == 1
    and .[0].syncedLyrics == "existing"
    and .[1].id == 2
    and (.[1].syncedLyrics | length) == 140000
' >/dev/null

echo "LRCLIB large-response merge tests passed."

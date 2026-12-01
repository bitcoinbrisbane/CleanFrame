#!/usr/bin/env bash
# Read-only snapshot of a Samsung TV over SDB. Changes nothing on the TV.
# Usage: scripts/tv-snapshot.sh <tv-ip> [path-to-sdb]
# Requires Developer Mode on the TV with this PC's IP as Host PC, and sdb (Tizen Studio).
set -euo pipefail

TV_IP="${1:?usage: $0 <tv-ip> [path-to-sdb]}"
SDB="${2:-$(command -v sdb || true)}"
[ -x "$SDB" ] || { echo "sdb not found; install Tizen Studio or pass its path" >&2; exit 1; }

OUT="$HOME/tv-snapshots/$(date +%Y%m%d-%H%M%S)-$TV_IP"
mkdir -p "$OUT"
chmod 700 "$OUT"

run() { # name, command... ; failures are recorded, not fatal
  local name="$1"; shift
  if "$@" >"$OUT/$name.txt" 2>&1; then echo "ok      $name"; else echo "FAILED  $name (see $OUT/$name.txt)"; fi
}

"$SDB" connect "$TV_IP" >"$OUT/connect.txt" 2>&1 || true
run devices    "$SDB" devices
run capability "$SDB" -s "$TV_IP:26101" capability
run apps       "$SDB" -s "$TV_IP:26101" shell 0 applist
run packages   "$SDB" -s "$TV_IP:26101" shell 0 pkgcmd -l

echo "Snapshot saved to $OUT (read-only; nothing on the TV was changed)"

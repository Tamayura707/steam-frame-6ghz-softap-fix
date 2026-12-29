#!/bin/bash
# sf6-linkfix: prepare the running copy of softapmanager used by the systemd drop-in.
# Tested source: SteamOS Frame softapmanager SHA256 8ddda336... (198888 bytes).
# Change: NOP the extra +0x10 on the nlmsg end bound in GetWifiInfo (file offset 0xbc4c).
# If SteamOS ships another version, do NOT guess: run the stock binary unchanged and log it.
set -u
SRC=/usr/bin/softapmanager
DIR=/var/lib/sf6-exp
DST=$DIR/softapmanager-boundsfix

STATE=/run/sf6-linkfix-state
SRC_SHA=8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0
PATCHED_SHA=497b7eb540933561c534054023e2f3ea8cccf6e61c51adafc2da928861fa7486
PATCH_OFFSET=48204   # 0xbc4c
ORIG_BYTES=08410091
log() { echo "sf6-linkfix: $*" >&2; }
fallback() {
  cp -- "$SRC" "$TMP" || exit 1
  chmod 0755 "$TMP" || exit 1
  chown root:root "$TMP" || exit 1
  mv -f -- "$TMP" "$DST" || exit 1
  log "FALLBACK to stock unpatched softapmanager: $1"
  echo "fallback: $1" > "$STATE" 2>/dev/null || true
  exit 0
}
[[ ! -L "$DIR" && $(stat -c %u:%a "$DIR") == 0:755 ]] || exit 1
TMP=$(mktemp "$DIR/.prepare.XXXXXXXX") || exit 1
trap 'rm -f -- "$TMP"' EXIT
src_sha=$(sha256sum "$SRC" | awk '{print $1}')
if [ "$src_sha" = "$SRC_SHA" ]; then
  cp -- "$SRC" "$TMP" || exit 1
  site=$(od -An -tx1 -j "$PATCH_OFFSET" -N 4 "$TMP" | tr -d ' \n')
  if [ "$site" != "$ORIG_BYTES" ]; then
    fallback "expected patch bytes $ORIG_BYTES at $PATCH_OFFSET, got $site"
  else
    printf '\x1f\x20\x03\xd5' | dd of="$TMP" bs=1 seek="$PATCH_OFFSET" conv=notrunc status=none || exit 1
    got=$(sha256sum "$TMP" | awk '{print $1}')
    if [ "$got" != "$PATCHED_SHA" ]; then
      fallback "patched hash mismatch: $got"
    else
      chmod 0755 "$TMP" || exit 1
      chown root:root "$TMP" || exit 1
      mv -f -- "$TMP" "$DST" || exit 1
      log "applied bounds fix to copy of $src_sha -> $PATCHED_SHA"
      echo "applied: $PATCHED_SHA" > "$STATE" 2>/dev/null || true
      exit 0
    fi
  fi
elif [ "$src_sha" = "$PATCHED_SHA" ]; then
  cp -- "$SRC" "$TMP" || exit 1
  chmod 0755 "$TMP" || exit 1
  chown root:root "$TMP" || exit 1
  mv -f -- "$TMP" "$DST" || exit 1
  log "stock binary already has the expected patched hash; copied unchanged"
  echo "applied: $PATCHED_SHA" > "$STATE" 2>/dev/null || true
  exit 0
else
  fallback "unknown softapmanager sha256 $src_sha (not the tested 8ddda336 build)"
fi

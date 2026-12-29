#!/bin/bash
set -euo pipefail
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
cd -- "$(dirname -- "$0")/../sf6-linkfix"
dir=/var/lib/sf6-exp
unit=/etc/systemd/system/softapmanager.service.d
conf=zz-sf6-boundsfix.conf
prep=prepare-softapmanager-boundsfix.sh
dst=$dir/softapmanager-boundsfix
fail() { echo "$*" >&2; exit 1; }
[[ $EUID == 0 ]] || fail 'Run with sudo.'
exec 9>/run/sf6-linkfix.lock
flock -n 9 || fail 'Another operation is in progress.'
[[ $(uname -m) == aarch64 ]] || fail 'Requires Steam Frame (aarch64).'
echo '8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0  /usr/bin/softapmanager' | sha256sum -c -
# Pin both files to the original DSH manual archive.
printf '%s  %s\n' 498c399ca54bcc9cd8a8f5aa19d4e056813d9d45bf6ef8b5deb6dc058b70ab56 "$conf" a59d8540e7519f06b4a121f7ab9a11657b298c215da57dcdc9bbcebb3178cde7 "$prep" | sha256sum -c - || fail 'Manual payload mismatch. No changes made.'
systemctl is-active --quiet softapmanager || fail 'Expected an active stock service.'
[[ -z $(systemctl show softapmanager -p DropInPaths --value) ]] || fail 'Existing override detected. No changes made.'
for file in "$dir" "$unit/$conf" "$unit"; do
  [[ ! -L $file ]] || fail "Unexpected symlink: $file"
done
[[ ! -e $dir && ! -e $unit/$conf ]] || fail 'Existing installation or files detected. No changes made.'
mkdir -m 0755 "$dir"
rollback() {
  set +e
  echo 'Install failed. Restoring original service.' >&2
  rm -f "$unit/$conf" || return 1
  systemctl daemon-reload && systemctl restart softapmanager || return 1
  rm -f "$dir/$prep" "$dst" /run/sf6-linkfix-state
  rmdir "$dir"
}
trap rollback EXIT
install -m 0755 "$prep" "$dir/$prep"
cmp "$prep" "$dir/$prep"
"$dir/$prep"
echo "497b7eb540933561c534054023e2f3ea8cccf6e61c51adafc2da928861fa7486  $dst" | sha256sum -c -
mkdir -p "$unit"
install -m 0644 "$conf" "$unit/$conf"
cmp "$conf" "$unit/$conf"
systemctl daemon-reload
systemctl restart softapmanager
sleep 2
systemctl is-active --quiet softapmanager
pid=$(systemctl show softapmanager -p MainPID --value)
[[ $(readlink "/proc/$pid/exe") == "$dst" ]]
echo "497b7eb540933561c534054023e2f3ea8cccf6e61c51adafc2da928861fa7486  $dst" | sha256sum -c -
trap - EXIT
echo 'Service started. Check association separately with Steam and diagnose.sh.'

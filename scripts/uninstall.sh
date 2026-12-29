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
[[ ! -L $dir && ! -L $unit && ! -L $unit/$conf ]] || fail 'Unexpected symlink.'
if ! cmp -s "$conf" "$unit/$conf" || ! cmp -s "$prep" "$dir/$prep"; then
  # Also recognize the original lab deployment, only as an exact pair.
  printf '%s  %s\n' 498c399ca54bcc9cd8a8f5aa19d4e056813d9d45bf6ef8b5deb6dc058b70ab56 "$unit/$conf" a59d8540e7519f06b4a121f7ab9a11657b298c215da57dcdc9bbcebb3178cde7 "$dir/$prep" | sha256sum -c - || fail 'Files differ or are absent. Review manually.'
fi
rm -- "$unit/$conf"
systemctl daemon-reload
systemctl restart softapmanager
sleep 2
systemctl is-active --quiet softapmanager
pid=$(systemctl show softapmanager -p MainPID --value)
[[ $(readlink "/proc/$pid/exe") == /usr/bin/softapmanager ]] || fail 'Stock process not confirmed. Retaining files.'
rm -f -- "$dir/$prep" "$dst" /run/sf6-linkfix-state
rmdir "$dir" || echo 'Retained nonempty directory.'
echo 'Original service restored.'

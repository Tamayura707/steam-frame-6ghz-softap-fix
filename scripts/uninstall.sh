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
  # Also recognize the previous automatic deployment, only as an exact pair.
  printf '%s  %s\n' 2d13b28c15dcfb9a98a1a71c10cf457b0213e458cbd134e609e1db00c79ba9ed "$unit/$conf" d3f115faddeff661f5e30910d08194ac4cd44c87b60b59d688ee6cfa2519c9dd "$dir/$prep" | sha256sum -c - || fail 'Files differ or are absent. Review manually.'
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

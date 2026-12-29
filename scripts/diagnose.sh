#!/bin/bash
set -eu
sha256sum /usr/bin/softapmanager
systemctl show softapmanager -p ActiveState -p MainPID -p NRestarts -p CPUUsageNSec
if [[ -r /run/sf6-linkfix-state ]]; then
  cut -d: -f1 /run/sf6-linkfix-state
fi
if iw dev wlanap info >/dev/null 2>&1; then
  iw dev wlanap info | awk '$1=="type" || $1=="channel"'
else
  echo 'Cannot query wlanap. Check adapter settings and permissions.'
fi
echo 'Sampling for 10 seconds...'
sleep 10
systemctl show softapmanager -p MainPID -p CPUUsageNSec

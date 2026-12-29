[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Steam Frame 6 GHz · Wireless Adapter stuck on “Waiting”

> [!WARNING]
> **The automatic installer and uninstaller were written by GPT and have not yet been tested on a Steam Frame. Use with caution.**

[Manual patch (.zip)](manual/sf6-linkfix-manual.zip) · [Diagnostics and installation](docs/installation.md)

After a headset reboot, the paired Valve wireless adapter may stay on “Waiting” and fail to reconnect even while streaming over home Wi-Fi still works.

**Unofficial case study · SteamOS 0.5.11 · build 20261201.6121205**  
This project investigates Steam Frame 6 GHz wireless adapter connection failures and explains how to diagnose the issue and restore automatic reconnection across reboots.

The workaround uses a local copy of the original program on the headset. This project does not distribute Valve’s proprietary binaries. We verified automatic reconnection across multiple reboots on the test headset.

## Does this match your device?

Check from a headset terminal while the adapter is enabled and trying to connect. These commands only read state.

```sh
iw dev
systemctl show softapmanager -p ActiveState -p MainPID -p CPUUsageNSec
```

In this case, `wlanap` was missing even though the service was active. Run the second command again after ten seconds. If the PID stays the same and CPU time increases by roughly ten billion nanoseconds, the service is using about one core. That combination is a useful clue. “Waiting” alone has several possible causes.

## What changed?

Profiling pointed to a busy loop during regulatory-domain processing. A local workaround corrected the message boundary used by the parser. The headset then created its access point on channel 37 and the PC joined automatically. We did not change the Windows driver or force a different country code.

See the [test timeline and limitations](docs/validation.md). If you share results, include the OS build, AP status and CPU time delta. Remove credentials, network names and device identifiers from logs.

[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Steam Frame 6 GHz · Wireless Adapter stuck on “Waiting”

After a headset reboot, streaming over home Wi-Fi still worked, but the paired Valve adapter could not reconnect. On the affected headset, a local change to `softapmanager` restored automatic 6 GHz association with the region left at **JP**.

**Unofficial case study · SteamOS 0.5.11 · build 20261201.6121205**  
This repository documents the investigation. It contains no installer or Valve binaries.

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

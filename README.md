[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Steam Frame 6 GHz · Wireless Adapter stuck on “Waiting”

> [!WARNING]
> **Compatibility warning — both installation methods**
> The manual workaround was tested only on Steam Frame running SteamOS 0.5.11 (build `20261201.6121205`). Do not install on a different build or if the original `softapmanager` SHA-256 differs from the [guide](docs/installation.md).
>
> Remove the workaround before upgrading SteamOS. If the override survives an update and the binary hash is unknown, the script skips patching but still starts an unmodified copy through the override. This does not restore Valve’s original service configuration. Check the new build before reinstalling.
>
> If the workaround is still installed after an update, we recommend removing it once you confirm that Valve’s fix restores reliable reconnection across headset reboots.

> [!WARNING]
> **The automatic installer and uninstaller were written by GPT and have not yet been tested on a Steam Frame. Use with caution.**
>
> **Automatic rollback is limited to installation.** If `install.sh` exits with an error after registering its cleanup handler, it attempts to remove the project override and restart the original service. Recovery can fail. Manual installation, uninstallation, failed Wi-Fi association and later reboots do not trigger this rollback.

[Manual patch (.zip)](manual/sf6-linkfix-manual.zip) · [Diagnostics and installation](docs/installation.md)

After a headset reboot, the paired Valve wireless adapter may stay on “Waiting” and fail to reconnect even while streaming over home Wi-Fi still works.

**Unofficial case study · SteamOS 0.5.11 · build 20261201.6121205**  
This project investigates Steam Frame 6 GHz wireless adapter connection failures and explains how to diagnose the issue and restore automatic reconnection across reboots.

The workaround uses a local copy of the original program on the headset. This project does not distribute Valve’s proprietary binaries. We verified automatic reconnection across multiple reboots on the test headset.

## Why does the adapter stay on “Waiting”?

**The headset’s hotspot manager, `softapmanager`, counted a 16-byte message header twice. A length then wrapped to zero, trapping the parser in a loop.** We traced this sequence on the build listed above.

1. **The parser read 16 bytes too far.** During regulatory checks, the manager used a Netlink message length that already included the 16-byte header. It added the header size again when calculating the end of the message, so it continued reading past the actual end.
2. **The step size became zero.** In the captured failure, the parser interpreted two bytes beyond the message as a length of `0xffff` (65,535). This passed the initial nonzero check. Rounding up to a multiple of four gave 65,536. Keeping only the low 16 bits turned that value into zero.
3. **The hotspot never started.** With a step size of zero, the thread kept reading the same location. It consumed nearly one CPU core while holding a lock needed for hotspot setup. The headset never created `wlanap`, leaving the PC adapter waiting for the 6 GHz network.

## Does this match your device?

Check from a headset terminal while the adapter is enabled and trying to connect. These commands only read state.

```sh
iw dev
systemctl show softapmanager -p ActiveState -p MainPID -p CPUUsageNSec
```

In this case, `wlanap` was missing even though the service was active. Run the second command again after ten seconds. If the PID stays the same and CPU time increases by roughly ten billion nanoseconds, the service is using about one core. That combination is a useful clue. “Waiting” alone has several possible causes.

## What changed?

A local workaround corrected the message boundary used by the parser. The headset then created its access point on channel 37 and the PC joined automatically. We did not change the Windows driver or force a different country code.

See the [test timeline and limitations](docs/validation.md). If you share results, include the OS build, AP status and CPU time delta. Remove credentials, network names and device identifiers from logs.

## Project credits and AI assistance

- **Tamayura707** reproduced the fault, coordinated the investigation, reviewed the code and verified reconnection across repeated headset reboots.
- **DSH** analyzed the runtime state, identified the parser issue and produced the original manual patch and systemd configuration.
- **GPT (OpenAI)** assisted with log analysis and CPU profiling, wrote the diagnostic, installation and removal scripts, and prepared the multilingual documentation and releases.

## License

This project uses [MITNC-1.0](LICENSE) (MIT + NO CLAUDE), a source-available license. It covers only the code, configuration and documentation that the project has the right to license. It grants no rights to Valve software, binaries or trademarks. This is an independent project, unaffiliated with and not endorsed by Valve.

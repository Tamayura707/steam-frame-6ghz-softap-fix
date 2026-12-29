[English](../README.md) · [简体中文](../README.zh-CN.md) · [日本語](../README.ja.md)

# Validation log · 29 December 2026 · Japan

**Scope:** One Steam Frame running SteamOS 0.5.11 (20261201.6121205), paired with a Realtek 8832CU Wireless LAN WiFi 6 USB NIC For Valve (driver 5.33.1028.2026) on Windows 11 24H2. All times are JST.

## Before the workaround

Windows recorded 297 failed joins (8002, reason 163851) between 14:34 and 15:22. This interval includes headset downtime. On a failed boot both sides reported JP, and the adapter's permitted channels included 37. The headset logged a create request but did not bring up the AP.

Two thread readings showed 94.7% and 96.4% CPU. A five-second profile captured 489 samples with no reported losses. Both CPU types showed the same small region of the service dominating cycle counts. The local debugger report attributes this to a parser loop that stopped advancing during regulatory-domain processing. This diagnosis has not been confirmed by Valve.

## What was tested

The local test used a modified copy of the service and kept the original executable intact. The final startup procedure checks the original build by hash before preparing a copy. An unrecognized binary is left unpatched.

| Windows event 8001 (JST) | Headset action | Result |
| --- | --- | --- |
| 15:48:07 | Start service with modified copy | Associated |
| 15:49:18 | Reboot with static copy | Associated |
| 15:50:11 | Restart service with startup preparation enabled | Associated |
| 15:51:15 | Reboot with final startup procedure | Associated automatically |

The Windows WLAN log independently confirms these four associations. The headset actions and radio measurements come from the local repair report. Only the last row tests a full reboot with the final startup procedure.

At 15:56:29 the station reported 313 seconds connected on channel 37 (6135 MHz, 160 MHz), with zero service restarts and about 0.87 seconds of cumulative service CPU time. The owner subsequently confirmed repeated reconnections without reporting an exact count.

## Limits

Association confirms a working wireless link. These checks do not measure sustained VR throughput, latency or stability after an OS upgrade. A separate pairing or driver issue may produce the same UI message. No compatibility claim is made for other builds or regions.

# Steam Frame 6 GHz SoftAP Fix

# v0.1.1-beta

## What changed and why

The manual ZIP now uses the same preparation script and systemd drop-in as the automatic installer. The old manual configuration cleared earlier `ExecStartPre` commands. Removing that reset preserves startup checks that Valve may add. The manual package also adopts the existing directory checks and unique temporary file. The underlying 6 GHz fix is unchanged.

## Upgrading from v0.1.0-beta

- Already using the automatic version? No changes are needed. If the manual version works, upgrading is optional.
- To update the manual version, stop streaming and use home Wi-Fi or the headset console. Verify the original hash in the guide. Back up both project files outside the service directory, then replace only those two files with the new ZIP contents. Preserve the documented ownership and permissions. Reboot and check the adapter. To roll back, restore both files from the backup and reboot.
- Tested target only: SteamOS 0.5.11 (20261201.6121205). Do not install on unknown builds. The new ZIP was checked against the repository files. This revision and the GPT-written automatic installer and uninstaller have not been tested on a headset.

[English](https://github.com/Tamayura707/steam-frame-6ghz-softap-fix/blob/v0.1.1-beta/docs/installation.md) · [简体中文](https://github.com/Tamayura707/steam-frame-6ghz-softap-fix/blob/v0.1.1-beta/docs/installation.zh-CN.md) · [日本語](https://github.com/Tamayura707/steam-frame-6ghz-softap-fix/blob/v0.1.1-beta/docs/installation.ja.md)

Manual ZIP SHA-256 `301a3676a61e3fd376013d0b32472f100290fece00db5956430ef2e78561f4ba`

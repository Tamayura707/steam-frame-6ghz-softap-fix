[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.md)

# Steam Frame · Diagnostics and installation

> [!WARNING]
> **The automatic installer and uninstaller were written by GPT and have not yet been tested on a Steam Frame. Use with caution.**
>
> **Automatic rollback is limited to installation.** If `install.sh` exits with an error after registering its cleanup handler, it attempts to remove the project override and restart the original service. Recovery can fail. Manual installation, uninstallation, failed Wi-Fi association and later reboots do not trigger this rollback.
>
> Keep a separate home Wi-Fi connection or local console available. A power loss or forced termination can prevent cleanup. A successful service start does not confirm a working link. An unknown hash can leave the override running an unpatched copy.

[SteamOS 0.5.11 · 20261201.6121205](validation.md)

If the workaround already works, leave it installed. Stop streaming and keep home Wi-Fi or a local terminal available. Restarting the service disconnects the dedicated link. Choose one installation method only.

## Check compatibility

On the headset, compare the original SHA-256 with the value below. Stop if it differs. The optional diagnostic runs from the full repository. A missing wlanap interface and about one core of CPU use for ten seconds match the observed symptoms.

```sh
sha256sum /usr/bin/softapmanager
```

```text
8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0
```

```sh
bash scripts/diagnose.sh
```

## [Manual patch (.zip)](../manual/sf6-linkfix-manual.zip)

Extract the two files from the original on-device workaround. Create the destination directories as root:root (0755) if missing. Copy the files with the modes below. Do not overwrite existing overrides or the original program.

| Headset path | Mode |
| --- | --- |
| `/var/lib/sf6-exp/prepare-softapmanager-boundsfix.sh` | root:root · 0755 |
| `/etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf` | root:root · 0644 |

After copying, reboot the headset. The preparation script runs at service startup. The archive does not include the GPT installer or uninstaller.

## Automatic alternative

From the full repository on the headset, review the scripts before using sudo. Requires Bash, systemd, coreutils, flock and iw. The installer checks the original hash and attempts rollback on failure.

The installer checks both files against the SHA-256 values of the original DSH manual package and copies them unchanged. The original configuration clears earlier `ExecStartPre` commands. Check for custom startup steps before installation.

```sh
sudo bash scripts/install.sh
```

## Verify

Confirm that Steam connects and wlanap is on 6 GHz. Check again after reboot. Do not share raw logs containing credentials.

## Remove

For manual removal, disable only this project’s override with the commands below. Verify that ExecStart points to /usr/bin/softapmanager before cleaning up project files. This also provides a recovery path if automatic rollback fails.

If recovery fails, stop retrying. Check the override path below. If the project override is already absent, skip the rename. If the `.disabled` destination exists, do not overwrite it. Confirm the active executable is `/usr/bin/softapmanager` and check the adapter separately. If the service remains down, keep the remaining files for troubleshooting.

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart -p MainPID
pid=$(systemctl show softapmanager -p MainPID --value)
[ "$pid" -gt 0 ] && sudo readlink "/proc/$pid/exe"
```

Optional GPT uninstaller (full repository). It checks the installed files before removal.

```sh
sudo bash scripts/uninstall.sh
```

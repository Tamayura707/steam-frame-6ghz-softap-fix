[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.md)

# Steam Frame · Diagnostics and installation

> [!WARNING]
> **The automatic installer and uninstaller were written by GPT and have not yet been tested on a Steam Frame. Use with caution.**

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

**v0.1.1-beta**　The manual and automatic methods now use the same files. Removing the empty `ExecStartPre=` preserves earlier startup commands. This package has not been tested on a headset. For an optional manual upgrade, verify the hash, back up both existing project files outside the service directory, replace only that pair using the permissions below and reboot. Restore the pair and reboot to roll back. Automatic installations need no update.

Extract both files from the manual ZIP. Create the destination directories as root:root (0755) if missing. Copy the files with the modes below. Do not overwrite unrelated overrides or the original program.

| Headset path | Mode |
| --- | --- |
| `/var/lib/sf6-exp/prepare-softapmanager-boundsfix.sh` | root:root · 0755 |
| `/etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf` | root:root · 0644 |

After copying, reboot the headset. The preparation script runs at service startup. The archive does not include the GPT installer or uninstaller.

## Automatic alternative

From the full repository on the headset, review the scripts before using sudo. Requires Bash, systemd, coreutils, flock and iw. The installer checks the original hash and attempts rollback on failure.

```sh
sudo bash scripts/install.sh
```

## Verify

Confirm that Steam connects and wlanap is on 6 GHz. Check again after reboot. Do not share raw logs containing credentials.

## Remove

For manual removal, disable only this project’s override with the commands below. Verify that ExecStart points to /usr/bin/softapmanager before cleaning up project files. This also provides a recovery path if automatic rollback fails.

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart
```

Optional GPT uninstaller (full repository). It checks the installed files before removal.

```sh
sudo bash scripts/uninstall.sh
```

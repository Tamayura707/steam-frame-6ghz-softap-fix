[English](../README.md) · [简体中文](../README.zh-CN.md) · [日本語](../README.ja.md)

# Steam Frame · Experimental scripts

**Already connected after the original workaround? Leave it installed.** No migration is required. The [device tests](validation.md) used the earlier deployment. These new wrappers have not been tested on SteamOS hardware. Use only on the tested build. Keep a separate home Wi-Fi or local console session available. Restarting the service interrupts the dedicated link.

**中文**　原修复已生效时无需重装。新版脚本尚未实机验证。先通过家庭 Wi-Fi 或本地终端操作，停止串流。下列命令在头显的仓库根目录执行，依次为诊断、可选安装、验证、可选卸载。不要连续执行全部步骤。

**日本語**　以前の修正で接続できている場合、再インストールは不要です。新しいスクリプトは実機で未検証です。配信を停止し、自宅の Wi-Fi または本体端末から操作してください。以下は本体上のリポジトリ直下で実行します。インストールと削除は必要な場合だけ行ってください。

## 1 · Diagnose / 诊断 / 診断

Copy the repository to the headset, preserving LF line endings. Review the scripts before granting root access. From the repository root run:

```sh
bash scripts/diagnose.sh
```

Look for a missing AP while connecting, a stable PID and almost one core of CPU time over ten seconds. The supported original SHA-256 is:

```text
8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0
```

## 2 · Optional install / 可选安装 / 導入

Only for the stock service on Steam Frame 0.5.11 build 20261201.6121205. Requires Bash, systemd, coreutils, flock and iw. Do not bypass hash checks or remove existing overrides to force installation.

```sh
sudo bash scripts/install.sh
```

The installer prepares a verified copy in `/var/lib/sf6-exp`, adds a systemd override and restarts the service. It attempts rollback on error. On later starts the preparation script copies unknown builds without patching them. A successful service start alone does not prove association.

## 3 · Verify / 验证 / 確認

Run the diagnostic again. Check that Steam reports a connected adapter and that wlanap is active on 6 GHz. Confirm automatic reconnection after a normal reboot when convenient. Do not post raw journals; they can include the hotspot passphrase.

## 4 · Optional uninstall / 可选卸载 / 削除

```sh
sudo bash scripts/uninstall.sh
```

The uninstaller recognizes this version and the exact original lab script/configuration pair. It removes the override and checks the running executable before cleaning up known files. If files differ, stop and review the changes.

If startup or rollback fails, inspect the service locally. Only if the following override belongs to this project, disable it by renaming it to a non-conf suffix, then reload and restart:

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart
```

Confirm the executable is `/usr/bin/softapmanager`. This emergency procedure leaves the working directory intact.

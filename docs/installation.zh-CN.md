[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.zh-CN.md)

# Steam Frame · 诊断与安装指南

> [!WARNING]
> **自动安装和卸载程序由 GPT 编写，暂未在 Steam Frame 实机上进行过测试，请谨慎使用。**
>
> **自动回滚仅限自动安装过程。** `install.sh` 注册清理程序后若因错误退出，会尝试移除本项目的覆盖配置并重启原服务，恢复可能失败。手动安装、卸载、Wi-Fi 连接失败或后续重启均不会触发这项回滚。
>
> 请保留家庭 Wi-Fi 或本地终端连接。断电或强制终止可能阻止清理。服务启动成功不代表链路已恢复。遇到未知哈希时，服务仍可能通过覆盖配置运行未打补丁的副本。

[SteamOS 0.5.11 · 20261201.6121205](validation.md)

已修复的设备无需重装。请停止串流，保留家庭 Wi-Fi 或本地终端连接。重启服务会断开专用链路。手动和自动安装二选一。

## 检查兼容性

在头显上核对原程序的 SHA-256，与下方数值不一致时请停止。可在完整仓库根目录运行诊断脚本。本例中 wlanap 缺失，服务在 10 秒内消耗了约一个核心的计算资源。

```sh
sha256sum /usr/bin/softapmanager
```

```text
8ddda336ddef4075737ead9178fb7a09bd55c085032b230f479171da597528c0
```

```sh
bash scripts/diagnose.sh
```

## [手动补丁 (.zip)](../manual/sf6-linkfix-manual.zip)

解压原实机修复方案的两个文件。缺失的目标目录请以 root:root、0755 创建。按下表放置文件，不要覆盖已有配置或系统原程序。

| 头显安装位置 | 权限 |
| --- | --- |
| `/var/lib/sf6-exp/prepare-softapmanager-boundsfix.sh` | root:root · 0755 |
| `/etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf` | root:root · 0644 |

复制后重启头显。准备脚本会随服务启动。压缩包不含 GPT 编写的自动安装和卸载程序。

## 自动安装（可选）

在头显上进入完整仓库根目录，先检查脚本再使用 sudo。需要 Bash、systemd、coreutils、flock 和 iw。安装程序会校验原文件，失败时尝试回滚。

自动安装程序按 DSH 原版手动包的 SHA-256 校验两个文件，原样复制。原版配置会清空此前的 `ExecStartPre` 命令，安装前请确认没有需要保留的自定义启动步骤。

```sh
sudo bash scripts/install.sh
```

## 验证

确认 Steam 显示已连接，且 wlanap 工作在 6 GHz。重启后再次检查。请勿分享含密钥的原始日志。

## 卸载

手动卸载时，仅停用本项目的覆盖配置。执行下列命令并确认 ExecStart 已指向 /usr/bin/softapmanager，再清理项目文件。自动回滚失败时也可使用此方法。

如果回滚失败，请停止反复安装，检查下方的配置路径。若本项目的覆盖文件已不存在，跳过重命名。若 `.disabled` 目标已存在，请勿覆盖。确认实际运行的是 `/usr/bin/softapmanager`，再单独检查适配器连接。若服务仍未启动，请保留剩余文件用于排查。

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart -p MainPID
pid=$(systemctl show softapmanager -p MainPID --value)
[ "$pid" -gt 0 ] && sudo readlink "/proc/$pid/exe"
```

可选的 GPT 自动卸载程序需要完整仓库，会先核对已安装文件。

```sh
sudo bash scripts/uninstall.sh
```

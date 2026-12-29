[English](installation.md) · [简体中文](installation.zh-CN.md) · [日本語](installation.ja.md) · [README](../README.zh-CN.md)

# Steam Frame · 诊断与安装指南

> [!WARNING]
> **自动安装和卸载程序由 GPT 编写，暂未在 Steam Frame 实机上进行过测试，请谨慎使用。**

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

```sh
sudo mv -n /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf /etc/systemd/system/softapmanager.service.d/zz-sf6-boundsfix.conf.disabled
sudo systemctl daemon-reload
sudo systemctl restart softapmanager
systemctl show softapmanager -p ActiveState -p ExecStart
```

可选的 GPT 自动卸载程序需要完整仓库，会先核对已安装文件。

```sh
sudo bash scripts/uninstall.sh
```

[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Steam Frame 6 GHz 无线适配器一直显示“等待中”

> [!WARNING]
> **自动安装和卸载程序由 GPT 编写，暂未在 Steam Frame 实机上进行过测试，请谨慎使用。**

[手动补丁 (.zip)](manual/sf6-linkfix-manual.zip) · [诊断与安装指南](docs/installation.zh-CN.md)

在一定条件下，头显重启后，Wi-Fi 仍可串流，但已配对的 Valve 适配器却无法重连，长时间处于等待中。

**非官方个案记录 · SteamOS 0.5.11 · 构建 20261201.6121205**  
本项目旨在解决 Steam Frame 6 GHz 无线适配器无法正常连接的问题，提供故障分析、诊断方法及持久化修复方案。

修复方案基于本地原始程序进行处理，不分发 Valve 专有二进制文件。原修复方案已通过多次实机重启验证。

## 如何判断症状是否一致
在头显已启用适配器并尝试连接时，从头显终端执行以下只读命令。

```sh
iw dev
systemctl show softapmanager -p ActiveState -p MainPID -p CPUUsageNSec
```

本例中服务处于 active 状态，但没有 `wlanap` 接口。间隔 10 秒再次执行第二条命令。如果 PID 没变，CPU 时间增加约 100 亿纳秒，说明服务平均占用约一个核心。仅凭“等待中”无法确定是同一问题。

## 修复结果

采样指向监管域处理过程中的忙循环。本地修正消息解析边界后，头显在信道 37 创建了热点，电脑自动接入。测试期间没有更换 Windows 驱动，也没有强制更改国家码。

详见[验证时间线与适用范围](docs/validation.md)。反馈时请注明系统构建号、热点接口状态和 CPU 时间增量。分享日志前请删除密钥、网络名称和设备标识。

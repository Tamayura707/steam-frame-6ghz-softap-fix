[English](README.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

# Steam Frame 6 GHz 无线适配器一直显示“等待中”

头显重启后，家庭 Wi-Fi 仍可串流，已配对的 Valve 适配器却无法重连。在这台头显上，本地修正 `softapmanager` 后，6 GHz 专用链路恢复了自动连接，地区保持 **JP**。

**非官方个案记录 · SteamOS 0.5.11 · 构建 20261201.6121205**  
仓库仅收录排查与验证文档，不含安装程序或 Valve 二进制文件。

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

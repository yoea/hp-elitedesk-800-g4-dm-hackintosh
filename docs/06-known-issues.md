# 06 · 已知问题与排查

## 1. 睡眠与唤醒

- 已完成长时间挂机与睡眠唤醒测试，稳定可用。
- 长时间运行任务时若使用 `caffeinate`，系统不会自动睡眠，这是预期行为。
- 若希望恢复自动睡眠，确保没有遗留 `caffeinate` 或阻止睡眠的断言：
  ```bash
  pmset -g assertions
  ```

## 2. 关机 `shutdown_stall` 报告

现象：每次关机后 `/Library/Logs/DiagnosticReports/` 会生成 `shutdown_stall_*.shutdownStall`。

- 这是 macOS 记录关机阶段某个进程未及时退出的诊断报告，重启后系统正常。
- 当前未找到稳定消除方法，属于无害遗留项。
- 如关机明显卡住数分钟，再检查报告内容与后台进程；单纯生成报告可忽略。

## 3. Siri 与内置麦克风

- 内置麦克风在「声音 → 输入」与语音备忘录中可用，但 Siri 报无法使用麦克风。
- 连接 AirPods Pro 后 Siri 正常（唤醒、识别、天气回答均正常）。
- 替代方案：AirPods、外接 USB 麦克风或带麦克风的耳机。
- 详情见 [`04-audio.md`](04-audio.md)。

## 4. 无线相关

### 无法使用隔空投送 / 接力 / 通用控制

Intel AC9560 + AirportItlwm 没有 AWDL 接口，属于硬件与驱动限制，无法通过改配置解决。详见 [`05-wireless-bluetooth.md`](05-wireless-bluetooth.md)。

### AirPlay 音频接收延迟约 4 秒

iPhone 音乐、抖音等 AirPlay 到本机可正常出声，但延迟约 4 秒。这是当前 Intel 无线方案/接收端的延迟表现，适合听歌、背景音频，不适合对嘴型或实时操作；详见 `05-wireless-bluetooth.md` 第 5 节。

### 拔网线后 AirPods 短暂卡顿

网络默认路由切换瞬间的 A2DP 抖动。切换输出设备恢复，或在路由器/网络设置上微调；详见 `05-wireless-bluetooth.md` 第 7 节。

### 蓝牙开关打不开 / AirPods 突然断开

本机曾因关闭「专用 Wi-Fi 地址」触发 `bluetoothd` 在 APFS 压缩页读取时 SIGBUS 崩溃，重启后恢复。排查：

```bash
ls -lt /Library/Logs/DiagnosticReports | grep bluetoothd
log show --last 15m --predicate 'eventMessage CONTAINS "apfs_pagein" OR eventMessage CONTAINS "hash mismatch" OR process == "bluetoothd"'
```

建议运行磁盘工具急救并备份数据；若频繁复现，考虑重装/更新系统或排查硬件。

### Wi-Fi 显示异常

- 服务名显示「Ethernet 2」、BSD 名为 `en2`：可在系统设置 → 网络重命名，不影响使用。
- 系统信息显示 `Network Service Inactive`、RSSI 为 0：AirportItlwm 统计接口不完整，以实际连接与 CoreWLAN 数据为准。
- 无 `awdl0/llw0`：正常现象（不支持 AWDL）。

## 5. 内存压力（8 GB）

8 GB 内存下，WindowServer、photoanalysisd、mediaanalysisd、Windows App 等同时运行时可能出现内存压力升高甚至 `JetsamEvent` 报告。建议：

- 关闭不用的常驻应用，尤其是照片分析、Windows 虚拟机等大内存应用。
- 可加装第二条 DDR4 SO-DIMM 扩展内存（本机有一个空闲插槽）。

## 6. Apple 服务与 UUID 一致性

- `config.plist` 中 `PlatformInfo → Generic → SystemUUID` 为系统注入的 SMBIOS UUID。
- 在部分 macOS 版本/配置下，`system_profiler SPHardwareDataType` 显示的 `Hardware UUID` 可能与注入值不一致；该差异可能影响 iMessage、iCloud、App Store 的设备一致性。
- 如遇 Apple 服务登录/验证异常：
  1. 核对 `platform-uuid` 与 SMBIOS 各项是否一致；
  2. 使用自己生成且稳定的 SMBIOS（不要与他人共用）；
  3. 尝试 `Reset NVRAM` 后再登录；
  4. 必要时重新生成一套 Serial/MLB/UUID/ROM。

## 7. DRM 与流媒体

- Hackintosh 核显通常无法通过 Apple TV+、Netflix 等受 FairPlay 保护的硬件 DRM 播放，可能出现黑屏或报错；这不是本 EFI 的主要目标。
- 浏览网页、本地视频、B 站/YouTube 等一般不受影响。

## 8. 系统设置界面卡顿 / 图标占位

- 部分版本 macOS 在 Hackintosh 上首次打开系统设置时，图标会短暂显示占位符或切换面板略慢；与后台 Spotlight/照片分析/低内存有关，未完全解决。
- 清理后台分析任务或增加内存通常可缓解。

## 9. 升级 macOS 前

- 备份当前可启动 EFI。
- 确认 SimpleHDA、AirportItlwm、IntelBluetoothFirmware/IntelBTPatcher/BlueToolFixup、Lilu 与 VirtualSMC 已有对应新系统版本。
- 大版本升级后如音频、Wi-Fi 或蓝牙失效，优先按对应驱动文档回退 EFI，不要覆盖唯一可启动的备份。

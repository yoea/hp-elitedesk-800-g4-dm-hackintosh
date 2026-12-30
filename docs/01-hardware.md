# 01 · 硬件清单与兼容性

## 机器信息

| 项目 | 值 |
|---|---|
| 机型 | HP EliteDesk 800 G4 DM 65W（Desktop Mini） |
| 主板/子系统 ID | `103c:845a` |
| 目标系统 | macOS 26.7.5（Build 25G450） |
| SMBIOS | `Macmini8,1` |
| Board ID | `Mac-7BA5B2DFE22DDD8C` |
| OpenCore | REL-106（1.0.6，2025-11-03） |

## 硬件明细

### CPU

- Intel Core i3-8100（Coffee Lake）
- 4 核 4 线程，3.6 GHz，L3 6 MB
- 无睿频；内核配置 `AppleXcpmCfgLock=true`

### 核显

- Intel UHD Graphics 630（Device ID `0x3e91`）
- `AAPL,ig-platform-id = 0000923e`（移动版/UHD 630 的 framebuffer）
- 显存动态最大 1536 MB，Metal 3
- 当前输出：4480×2520 HiDPI（UI 2240×1260 @ 60 Hz），接口识别为 Thunderbolt/DisplayPort

### 内存

- 8 GB DDR4-2400
- 已插 1 条 Samsung M471A1K43DB1-CTD（8 GB）
- 另一个 SO-DIMM 插槽为空

### 存储

- Great Wall GT35 256 GB NVMe（PCIe x4，TRIM 支持）
- EFI 分区：`disk0s1`（209.7 MB，FAT32）
- APFS 系统卷为 sealed snapshot；SIP 开启（`csr-active-config = 00000000`）

### 网络

- **有线**：Intel I219LM7 PCIe Gigabit Ethernet（`8086:15bb`，子系统 `103c:83e2`），驱动 `IntelMausiEthernet`
- **无线 + 蓝牙**：Intel Wireless-AC 9560 CNVi 组合卡（M.2 2230 CNVi 插槽）
  - Wi-Fi：802.11a/b/g/n/ac，2×2 MIMO，使用 `AirportItlwm`
  - 蓝牙：LMP 5.1，USB 传输，使用 `IntelBluetoothFirmware` + `IntelBTPatcher` + `BlueToolFixup`
  - 已安装 2 根天线（协商速率 1732 Mbps / 160 MHz 证明双路天线均工作）

### 音频

- Conexant CX20632，Cannon Lake PCH cAVS（HDA 路径 `PciRoot(0x0)/Pci(0x1F,0x3)`）
- 使用 `SimpleHDA 1.0.3`，`layout-id = 20`（`14000000`）
- `AppleALC` 已保留在 EFI 中但处于禁用状态

## 兼容性总览

| 功能 | 结果 | 说明 |
|---|---|---|
| 引导 / 关机 / 重启 | ✅ | OpenCore GUI 引导；关机有良性 `shutdown_stall` 报告 |
| 睡眠 / 唤醒 | ✅ | 长时间挂机与睡眠唤醒测试稳定 |
| 核显加速 / Metal / HiDPI | ✅ | UHD 630，硬件编解码可用 |
| 音频输出 | ✅ | 内置扬声器、前面板左右两个 3.5 mm 接口输出正常 |
| 耳麦输入 | ✅ | 组合耳麦孔麦克风在语音备忘录等应用可用 |
| 内置麦克风 + Siri | ⚠️ | 录音可用；Siri 不识别内置麦克风，AirPods Pro 麦克风正常 |
| 有线网络 | ✅ | I219LM7 千兆 |
| Wi-Fi | ✅ | 5 GHz 160 MHz，实测 1732 Mbps、RSSI -38 dBm |
| 蓝牙音频 / HID | ✅ | AirPods Pro 播放、电量显示、麦克风正常 |
| AirPlay 音频接收 | ✅ | iPhone 音乐/抖音等可把声音输出到本机，延迟约 4 秒 |
| AirDrop / Handoff / Universal Control / Sidecar | ❌ | 无 AWDL 接口，Intel Wi-Fi 驱动不支持 |
| DRM 流媒体（Apple TV+、Netflix 等） | ⚠️ | 黑苹果核显通常不可用，未作为目标 |
| iMessage / iCloud | ⚠️ | 可用性依赖 SMBIOS 与硬件 UUID 一致性，见 `06-known-issues.md` |

# HP EliteDesk 800 G4 DM 65W · macOS 26 Hackintosh

基于 **OpenCore** 的 HP EliteDesk 800 G4 DM（65W）黑苹果 EFI 方案，目标系统为 **macOS 26.7.5 (25G450)**，SMBIOS 采用 `Macmini8,1`。日常启动、睡眠、核显 HiDPI、音频、Wi-Fi、蓝牙与 AirPods Pro 均已可用。

> ⚠️ 本仓库中的 `EFI/OC/config.plist` 已脱敏：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 均为占位符。**直接用它启动或登录 Apple 服务前，请先生成你自己的 SMBIOS 信息**，方法见下方「快速开始」。

## 硬件配置

| 部件 | 型号 |
|---|---|
| 机型 | HP EliteDesk 800 G4 DM 65W（子系统 `103c:845a`） |
| CPU | Intel Core i3-8100（4 核 4 线程，3.6 GHz） |
| 核显 | Intel UHD Graphics 630（`0x3e91`，Metal 3） |
| 内存 | 8 GB DDR4-2400（单条，另一个插槽空闲） |
| 存储 | Great Wall GT35 256 GB NVMe（PCIe x4） |
| 有线网卡 | Intel I219LM7（`8086:15bb`） |
| 无线/蓝牙 | Intel Wireless-AC 9560 CNVi（802.11ac 2×2 + Bluetooth 5.1） |
| 音频 | Conexant CX20632（Cannon Lake PCH cAVS，layout-id 20） |
| 显示器 | 4480×2520 HiDPI，2240×1260 @ 60 Hz |

## 当前状态

| 功能 | 状态 | 备注 |
|---|---|---|
| 启动 / 重启 / 睡眠唤醒 | ✅ | 睡眠测试稳定；关机仍会生成 `shutdown_stall` 报告（良性） |
| 核显 / HiDPI / 刷新率 | ✅ | UHD 630 + WhateverGreen；DRM 流媒体一般不可用 |
| 音频输出 / 耳麦 | ✅ | SimpleHDA；内置扬声器、前面板两个耳机孔均正常 |
| 内置麦克风 / Siri | ⚠️ | 录音可用，但 Siri 不识别内置麦克风；连接 AirPods Pro 时可正常使用 Siri |
| 有线网络 | ✅ | IntelMausiEthernet |
| Wi-Fi | ✅ | AirportItlwm；实测 5 GHz 160 MHz，双天线 2×2 |
| 蓝牙 / AirPods Pro | ✅ | 音频、电量、麦克风正常；拔网线瞬间可能短暂卡顿 |
| AirPlay 音频接收（隔空播放） | ✅ | iPhone 音乐/抖音等可输出到本机，延迟约 4 秒 |
| 隔空投送 / 接力 / 通用控制 | ❌ | Intel 网卡无 AWDL，属于硬件/驱动限制 |

更详细的验证记录与限制见 [`docs/07-testing-and-status.md`](docs/07-testing-and-status.md)。

## 快速开始

1. **生成你自己的 SMBIOS（重要）**
   使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 选择 `Macmini8,1`，生成一套新的 `SystemSerialNumber`、`MLB`、`SystemUUID`。
   - 把生成的序列号、MLB 填入 `EFI/OC/config.plist` → `PlatformInfo` → `Generic`。
   - `SystemUUID` 填入生成的 UUID。
   - `ROM` 建议设为有线网卡 **en0 的 6 字节 MAC 地址**（十六进制，不带冒号），否则使用随机 6 字节值。
   - 不要直接使用仓库内的占位符，也不要把填好的 config 提交回公开仓库。

2. **备份现有 EFI**，然后把本仓库的 `EFI/` 目录完整复制到 ESP 分区（FAT32，即 `diskutil list` 中的 EFI 分区）根目录。

3. **BIOS 设置**（参考 [`docs/03-install-and-bios.md`](docs/03-install-and-bios.md)）：UEFI 启动、关闭 Secure Boot、关闭 Fast Boot、关闭 VT-d、SATA AHCI、关闭 CSM。

4. 重启并选择 OpenCore 引导。首次使用新 SMBIOS 可能需要清一次 NVRAM（OpenCore 启动菜单中的 `Reset NVRAM`）。

## 目录结构

```text
.
├── EFI/                       # OpenCore 引导文件（config.plist 已脱敏）
├── docs/                      # 详细技术文档
│   ├── 01-hardware.md         # 硬件清单与兼容性
│   ├── 02-software-and-efi.md # OpenCore 配置、kext、ACPI、DeviceProperties
│   ├── 03-install-and-bios.md # BIOS 建议与安装步骤
│   ├── 04-audio.md            # SimpleHDA 音频方案与限制
│   ├── 05-wireless-bluetooth.md # Intel AC9560 Wi-Fi / 蓝牙说明
│   ├── 06-known-issues.md     # 已知问题与排查
│   ├── 07-testing-and-status.md # 验证方法、完成度评估
│   └── 08-changelog.md        # 变更记录
├── scripts/
│   └── check-privacy.sh       # 提交前检查 config 是否仍为占位符
├── .gitignore
├── LICENSE
└── README.md
```

## 已知问题（简版）

- 内置麦克风无法唤起 Siri（连接 AirPods Pro 或外接麦克风正常）。
- 无隔空投送、接力、通用控制、随航、Apple Watch 解锁、iPhone 镜像等需要 AWDL 的功能。
- 拔掉网线后 AirPods 可能短暂卡顿，切换一次输出设备可恢复。
- 关机时仍生成 `shutdown_stall` 报告（不影响使用）。
- 8 GB 内存下偶发内存压力（WindowServer / photoanalysisd）。

## 隐私与安全

- 仓库不含三码（序列号 / MLB / UUID / ROM）、真实 MAC 地址、Apple ID、Wi-Fi 名称、IP、用户名或 SSH 信息。
- 提交前可运行 `./scripts/check-privacy.sh` 自查。
- 使用黑苹果 EFI 有风险，请先备份数据与原有 EFI；本项目不对任何数据丢失或 Apple 服务异常负责。

## 致谢

感谢 OpenCore / Acidanthera 团队，OpenIntelWireless（AirportItlwm、itlwm、IntelBluetoothFirmware、IntelBTPatcher），SimpleHDA 作者，以及 Lilu、VirtualSMC、WhateverGreen、AppleALC、IntelMausiEthernet、NVMeFix、RestrictEvents、FeatureUnlock、USBPorts 等项目的维护者。各第三方组件的版权与许可归其原作者所有。

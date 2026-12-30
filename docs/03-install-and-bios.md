# 03 · BIOS 设置与安装步骤

## 1. 推荐的 BIOS 设置

不同 BIOS 版本菜单名称可能略有差异，以下为 HP EliteDesk 800 G4 DM 上使该 EFI 稳定工作的推荐值：

| 设置 | 建议 | 原因 |
|---|---|---|
| Boot Mode | UEFI（关闭 Legacy/CSM） | OpenCore 以 UEFI 方式引导 |
| Secure Boot | Disabled | 未签名 kext / OpenCore |
| Fast Boot | Disabled | 避免跳过 USB 与设备初始化 |
| VT-d | Disabled | 配合 `DisableIoMapper = true` |
| TPM Device | Disabled / Hidden（若可选） | 配合 `SSDT-TPM-Off` 与 ACPI 重命名 |
| SATA Emulation | AHCI | NVMe 不受影响，但建议统一 |
| USB Boot | Enabled | 安装阶段需要 |
| Above 4G Decoding | Enabled（若存在） | 便于大 BAR / 核显初始化 |
| CFG Lock | 能关则关，不能关保持默认 | 配置中已启用 `AppleXcpmCfgLock` |
| Wake on LAN / 网络唤醒 | 按需 | 不影响基础启动 |
| 板载音频 | Enabled | 使用 SimpleHDA |
| 板载网卡 | Enabled | 使用 IntelMausiEthernet |
| 无线/蓝牙 | Enabled | AC9560 使用 OpenIntelWireless 方案 |

> 本机已验证的组合：UEFI 启动、Secure Boot 关闭、VT-d 关闭、TPM 禁用、SIP 开启（`csr-active-config = 00000000`）。

## 2. 准备安装介质（概览）

1. 准备一个 16 GB 以上 U 盘，格式化为 GUID 分区 + APFS（或按 macOS 安装器要求制作）。
2. 通过 `macrecovery.py` 或另一台 Mac 上的 `createinstallmedia` 制作 macOS 26 安装盘。
3. 用 OpenCore 的 `DiskUtil`（`diskutil`）把 U 盘的 EFI 分区挂载为可写，把本仓库 `EFI/` 放入根目录。
4. **先在 `config.plist` 中填入自己的 SMBIOS（Serial / MLB / UUID / ROM）**。
5. 从 U 盘启动，进入 OpenCore 菜单选择安装器；必要时先用 Reset NVRAM。

## 3. 安装到内置 NVMe

1. 安装过程中用「磁盘工具」抹掉目标 APFS 容器/分区为 APFS（GUID 分区图）。
2. 安装完成后，把 `EFI/` 复制到内置 NVMe 的 EFI 分区（`disk0s1`）。
3. 若需要挂载 EFI 分区：终端执行 `sudo diskutil mountReadOnly disk0s1`（只读查看/备份），写入时使用 `sudo diskutil mount disk0s1`。
4. 重启进入 OpenCore，启动内置磁盘上的 macOS。

## 4. 首次进入系统后的检查

```bash
# 确认已加载的驱动
kextstat | grep -iE 'Lilu|VirtualSMC|SimpleHDA|AirportItlwm|IntelBluetooth|BlueToolFixup|WhateverGreen|IntelMausi'

# 核对系统版本与 SMBIOS 机型
sw_vers
system_profiler SPHardwareDataType | grep -E 'Model Name|Model Identifier'

# 无线与蓝牙
system_profiler SPAirPortDataType
system_profiler SPBluetoothDataType

# 音频设备
system_profiler SPAudioDataType
```

预期：

- `AirportItlwm`、`SimpleHDA`、`IntelBluetoothFirmware`、`IntelBTPatcher`、`BlueToolFixup` 均已加载。
- 音频中至少出现「内建输出」「内建线路输出」「内建线路输入」。
- 蓝牙可打开并连接 AirPods；Wi-Fi 可连接 5 GHz 网络。

## 5. 安装后建议

- 立即备份一份可启动的 EFI（连同你自己的 SMBIOS 配置）到独立介质。
- 首次登录 Apple 服务前确认网络正常；如果 iMessage / iCloud 异常，先检查 SMBIOS 与硬件 UUID，再考虑 `Reset NVRAM`。
- 关闭不必要的扩展或自动更新，避免 macOS 大版本升级导致 kext 不兼容。
- 不要把填入个人 SMBIOS 的 `config.plist` 上传到公开仓库。

# 02 · OpenCore 与 EFI 配置详解

> 说明：本文档描述的是**脱敏后的 EFI**。`config.plist` 中 `PlatformInfo → Generic` 的 `SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 为占位符，使用前必须替换为你自己的值。

## 1. 版本信息

| 组件 | 版本 |
|---|---|
| OpenCore | REL-106（1.0.6，2025-11-03） |
| 目标 macOS | 26.7.5 (25G450) |
| SMBIOS | `Macmini8,1` |
| Board ID | `Mac-7BA5B2DFE22DDD8C` |
| 启动参数 | `keepsyms=1 igfxonln=1` |
| SIP | 开启（`csr-active-config = 00000000`） |
| SecureBootModel | Disabled（`Misc → Security`） |

## 2. EFI 目录结构

```text
EFI/
├── APPLE/UPDATERS/MULTIUPDATER/   # 固件更新器占位（保留）
├── BOOT/BOOTx64.efi               # OpenCore 引导入口
└── OC/
    ├── ACPI/                      # 14 个 SSDT
    ├── Drivers/                   # 6 个驱动（5 个启用）
    ├── Kexts/                     # 16 个 kext（含 1 个未加载）
    ├── Resources/                 # OpenCanopy 主题、字体、音频、图标
    ├── Tools/                     # CleanNvram / OpenShell / ResetSystem
    ├── OpenCore.efi
    └── config.plist               # 已脱敏
```

## 3. Kext（内核扩展）

| Kext | 版本 | 是否启用 | 用途 |
|---|---|---|---|
| Lilu | 1.7.1 | ✅ | 内核 patch 框架 |
| VirtualSMC | 1.3.7 | ✅ | SMC 模拟 |
| SMCProcessor | 1.3.7 | ✅ | CPU 传感器 |
| SMCSuperIO | 1.3.7 | ✅ | 风扇/温度/电压传感器 |
| WhateverGreen | 1.7.0 | ✅ | 核显驱动、framebuffer 补丁 |
| SimpleHDA | 1.0.3 | ✅ | CX20632 音频（替代 AppleALC） |
| AppleALC | 1.9.6 | ❌ | 留在 Kexts 文件夹但禁用，未加载 |
| IntelMausiEthernet | 2.5.5d0 | ✅ | I219LM7 有线网卡 |
| USBPorts | 1.0 | ✅ | USB 端口映射（无 executables，仅 Info.plist） |
| NVMeFix | 1.1.3 | ✅ | NVMe 电源/兼容性修补 |
| AirportItlwm | 2.7.104 | ✅ | Intel Wi-Fi（原生 AirPort 界面） |
| itlwm | 2.3.0 | ❌ | 留在 Kexts 文件夹但未在 Kernel → Add 中启用 |
| IntelBluetoothFirmware | 2.5.0 | ✅ | Intel 蓝牙固件上传 |
| IntelBTPatcher | 2.5.0 | ✅ | Intel 蓝牙补丁 |
| BlueToolFixup | 2.7.1 | ✅ | macOS 12+ 蓝牙协议修复 |
| RestrictEvents | 1.1.7 | ✅ | 屏蔽不需要的更新/事件提示 |
| FeatureUnlock | 1.1.9 | ✅ | 解锁新机型功能 |

加载顺序严格遵循依赖：Lilu 在 SimpleHDA 之前、VirtualSMC 在 SMCProcessor/SMCSuperIO 之前、IntelBTPatcher/BlueToolFixup 在 IntelBluetoothFirmware 之后。

## 4. ACPI（SSDT 与重命名补丁）

启用的 SSDT：

- `SSDT-TPM-Off.aml` — 关闭 TPM
- `SSDT-AWAC-HPET-RTC.aml` — AWAC/HPET/RTC 修正
- `SSDT-PLUG.aml` — CPU 电源管理注入
- `SSDT-PMCR.aml`
- `SSDT-PPMC.aml`
- `SSDT-MCHC.aml`
- `SSDT-XOSI.aml` — 配合 `_OSI` 重命名为 `XOSI`
- `SSDT-XSPI.aml`
- `SSDT-DMAC.aml`
- `SSDT-USBX.aml` — USB 供电属性
- `SSDT-EC.aml` — 模拟 EC
- `SSDT-WAK.aml` — 配合 `_WAK` 重命名
- `SSDT-PTS.aml` — 配合 `_PTS` 重命名
- `SSDT-MATH.aml` — 配合 `MATH._STA` 重命名

启用的 ACPI Patch：

| Comment | 说明 |
|---|---|
| `change TPM._STA -> TPM.XSTA` | 隐藏 TPM |
| `change _OSI to XOSI` | 配合 SSDT-XOSI |
| `change _WAK to XWAK` | 配合 SSDT-WAK |
| `change _PTS to XPTS` | 配合 SSDT-PTS |
| `change MATH._STA to MATH.XSTA (pair with SSDT-MATH)` | 关闭 MATH 设备 |

ACPI Quirks 全部为 `false`，`ACPI → Delete` 为空。

## 5. DeviceProperties

### 音频路径 `PciRoot(0x0)/Pci(0x1F,0x3)`

| 属性 | 值 |
|---|---|
| `layout-id` | `14000000`（即 20） |
| `model` | `Cannon Lake PCH cAVS` |
| `device_type` | `Audio device` |
| `AAPL,slot-name` | `Internal@0,31,3` |
| `No-hda-gfx` | `00000000` |

### 核显路径 `PciRoot(0x0)/Pci(0x2,0x0)`

| 属性 | 值 |
|---|---|
| `AAPL,ig-platform-id` | `0000923e` |
| `AAPL,GfxYTile` | `01000000` |
| `graphic-options` | `0c000000` |
| `framebuffer-patch-enable` | `01000000` |
| `framebuffer-con0-enable / busid / index / flags / type` | `01000000` / `01000000` / `01000000` / `c7030000` / `00080000` |
| `framebuffer-con1-enable / busid / index / flags / type` | `01000000` / `02000000` / `02000000` / `c7030000` / `00080000` |
| `framebuffer-con2-enable / busid / index / flags / type` | `01000000` / `04000000` / `03000000` / `c7030000` / `00080000` |

三路 connector 信息用于 mDP/DP 输出与内置屏探测，当前通过 DisplayPort/Thunderbolt 输出 HiDPI。

## 6. 关键 Quirks

### Booter

- `AvoidRuntimeDefrag = true`
- `DevirtualiseMmio = true`
- `EnableSafeModeSlide = true`
- `ProvideCustomSlide = true`
- `RebuildAppleMemoryMap = true`
- `SetupVirtualMap = true`
- `SyncRuntimePermissions = true`
- Patch：`Skip Board ID check`（启用，Count/Limit 0）

### Kernel

- `AppleXcpmCfgLock = true`
- `AppleXcpmExtraMsrs = false`
- `CustomSMBIOSGuid = true`
- `DisableIoMapper = true`（配合 BIOS 关闭 VT-d）
- `DisableLinkeditJettison = true`
- `DisableRtcChecksum = true`
- `LapicKernelPanic = true`
- `PanicNoKextDump = true`
- `PowerTimeoutKernelPanic = true`
- `ThirdPartyDrives = true`
- `XhciPortLimit = false`
- `ExtendBTFeatureFlags = false`
- `Scheme`: `FuzzyMatch = true`，`KernelArch = x86_64`，`KernelCache = Auto`

### UEFI

- `EnableVectorAcceleration = true`
- `ReleaseUsbOwnership = true`
- `RequestBootVarRouting = true`
- `UnblockFsConnect = true`
- `APFS → EnableJumpstart = true`，`HideVerbose = true`，`MinDate/MinVersion = -1`

## 7. Drivers

| Driver | 是否启用 | 备注 |
|---|---|---|
| `HfsPlus.efi` | ✅ | HFS 文件系统读取 |
| `OpenRuntime.efi` | ✅ | OpenCore 运行时服务（必需） |
| `AudioDxe.efi` | ✅ | 开机音频 |
| `ResetNvramEntry.efi` | ✅ | 参数 `--preserve-boot`，保留启动项清理 NVRAM |
| `OpenCanopy.efi` | ✅ | GUI 引导界面 |
| `apfs_aligned.efi` | ❌ | 保留未启用 |

## 8. NVRAM 与主题

- `boot-args = keepsyms=1 igfxonln=1`
- `csr-active-config = 00000000`（SIP 开启）
- `run-efi-updater = No`
- `prev-lang:kbd = en-US:0`
- `revpatch = sbvmm`（RestrictEvents）
- `bluetoothExternalDongleFailed = 00`
- `bluetoothInternalControllerInfo = 0000000000000000000000000000`
- `ForceDisplayRotationInEFI = 0`
- `SystemAudioVolume = 46`
- `WriteFlash = true`，`LegacyOverwrite = false`

引导界面：`PickerMode = External`，风格 `Acidanthera\GoldenGate`，`ShowPicker = true`，`Timeout = 5`，`HideAuxiliary = true`。

## 9. SMBIOS 与隐私处理

仓库里的 `config.plist` 仅保留以下占位符：

```text
PlatformInfo → Generic:
  SystemSerialNumber = REPLACE_WITH_GENSMBIOS_SERIAL
  MLB                = REPLACE_WITH_GENSMBIOS_MLB
  SystemUUID         = 00000000-0000-0000-0000-000000000000
  ROM                = 000000000000（6 字节全 0）
```

生成自己的信息：

1. 运行 GenSMBIOS，选择 `Macmini8,1`，得到新的 Serial / MLB / UUID。
2. 将 Serial、MLB、UUID 填入上述字段。
3. `ROM` 在 OpenCore 的 config 编辑器中设为 Data 类型、6 字节；推荐使用有线网卡 `en0` 的 MAC 地址（去掉冒号，例如 `aabbccddeeff`）。
4. 不要照抄别人的三码；不要把自己填好的 `config.plist` 提交到公开仓库。

## 10. 更新建议

- 更新 OpenCore 或 kext 前先完整备份 `EFI/` 与当前可启动的 EFI 分区。
- 大版本 macOS 升级前先确认 Lilu / VirtualSMC / WhateverGreen / AirportItlwm / IntelBluetoothFirmware / SimpleHDA 已有兼容版本。
- 由于 SimpleHDA 是针对当前音频 codec 与系统版本的定制驱动，升级系统后若音频失效，优先检查 SimpleHDA 兼容性。
- 修改 SMBIOS 或更换 kext 后，建议 Reset NVRAM 再测试登录 Apple 服务。

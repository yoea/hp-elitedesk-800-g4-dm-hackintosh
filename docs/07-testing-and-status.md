# 07 · 验证方法与完成度评估

> 验证时间：2026-12-30（macOS 26.7.5，OpenCore REL-106）

## 1. 驱动加载检查

```bash
kextstat | grep -iE 'Lilu|VirtualSMC|SimpleHDA|AirportItlwm|itlwm|AppleALC|IntelBluetooth|BlueToolFixup|IntelBTPatcher|IntelMausi|WhateverGreen|NVMeFix|RestrictEvents|FeatureUnlock'
```

已加载（版本）：

- `Lilu 1.7.1`
- `VirtualSMC 1.3.7`、`SMCProcessor 1.3.7`、`SMCSuperIO 1.3.7`
- `SimpleHDA 1.0.3`
- `IntelMausiEthernet 2.5.5d0`
- `NVMeFix 1.1.3`
- `AirportItlwm 2.7.104`
- `RestrictEvents 1.1.7`
- `FeatureUnlock 1.1.9`
- `IntelBluetoothFirmware 2.5.0`、`IntelBTPatcher 2.5.0`、`BlueToolFixup 2.7.1`
- `WhateverGreen 1.7.0`

未加载（预期）：`AppleALC`、`itlwm`。

## 2. 显示与显卡

- `system_profiler SPDisplaysDataType`：Intel UHD Graphics 630，Metal 3，4480×2520，UI 2240×1260 @ 60 Hz，Main Display。
- 实测无闪烁、HiDPI 正常。

## 3. 网络与蓝牙

- 有线：Intel I219LM7 识别正常。
- Wi-Fi：CoreWLAN 读取当前链路：

  | 指标 | 值 |
  |---|---|
  | PHY | 802.11ac |
  | 信道 | 40（5 GHz） |
  | 频宽 | 160 MHz |
  | RSSI | -38 dBm |
  | 协商速率 | 1732 Mbps |

- 延迟：网关约 1.5 ms / 外网约 18.7 ms，均 0% 丢包。
- 蓝牙：LMP 5.1，AirPods Pro 已连接，RSSI 约 -56 ~ -64 dBm，A2DP/HFP/AACP 正常。
- Siri：连接 AirPods Pro 时可唤醒并正确回答天气。
- AirPlay 接收：iPhone 音乐/抖音可输出到本机，延迟约 4 秒。

## 4. 音频

`system_profiler SPAudioDataType` 可看到：

- 内建输出（2 通道）
- 内建线路输出（2 通道）
- 内建线路输入（2 通道）
- AirPods Pro 输出/输入

实测内置扬声器、前面板左右接口输出与耳麦收音正常；内置麦克风不被 Siri 采纳。

## 5. 已知异常快照

| 项目 | 结果 |
|---|---|
| `shutdown_stall` 报告 | 关机后仍生成（良性） |
| 内存压力 | 8 GB 下偶发，WindowServer/photoanalysisd 占用高 |
| bluetoothd APFS 校验错误 | 2026-12-30 出现一次，重启恢复；详见 `05-wireless-bluetooth.md` 第 6 节 |
| 系统设置图标占位/切换偏慢 | 偶发，未根治 |
| Hardware UUID 与注入 SystemUUID | 检测到不一致，需按需复查 |

## 6. 与原生 Intel Mac 对比的完成度

以下为基于当前功能的主观测评（满分 100%）：

| 维度 | 估计 | 说明 |
|---|---|---|
| 启动 / 稳定性 / 睡眠唤醒 | 90–95% | 长期挂机稳定；有良性关机报告 |
| 核显 / 显示 / HiDPI | 90% | 4K HiDPI 正常；DRM 流媒体受限 |
| 音频 | 80% | 输出与耳麦收音完整；Siri 内置麦克风不可用 |
| 网络 / 蓝牙 | 85% | Wi-Fi 5 GHz 满速、蓝牙音频/麦克风完整；偶发 A2DP 瞬时卡顿 |
| Apple Continuity 生态 | 40–50% | 无 AirDrop/接力/通用控制等，为最大扣分项 |
| Apple 账号服务 | 85–90% | 基本可用，但需保证 SMBIOS/UUID 一致 |

**综合评价**：

- 与同代原生 Intel Mac mini 相比：约 **85%**；
- 日常使用体感：约 **90%**；
- 严格功能完整度：约 **80–85%**。

主要差距集中在 Intel 无线网卡缺少 AWDL 连续互通、内置麦克风 Siri、关机报告，以及黑苹果普遍存在的 DRM/固件层差异。

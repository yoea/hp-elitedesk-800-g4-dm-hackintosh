# 04 · 音频方案（Conexant CX20632 + SimpleHDA）

## 硬件与驱动

- Codec：**Conexant CX20632**（HP EliteDesk 800 G4 DM 板载）
- HDA 控制器：Cannon Lake PCH cAVS，`PciRoot(0x0)/Pci(0x1F,0x3)`
- 驱动：**SimpleHDA 1.0.3**（`cn.laobamac.SimpleHDA`）
- `layout-id = 20`（config 中为 `14000000`）
- `AppleALC 1.9.6` 保留在 `EFI/OC/Kexts` 但**禁用**，不会加载

### 为什么不用 AppleALC

macOS 26 环境下 AppleALC 依赖的 AppleHDA 路径已不适用，强行使用会出现无声或输入设备消失。因此改用 SimpleHDA 直接接管该 codec，并保留 AppleALC 仅作备查。**不要同时启用两者。**

## 实测工作状态

| 场景 | 结果 |
|---|---|
| 内置扬声器播放音乐 | ✅ 正常 |
| 前面板左侧 3.5 mm 耳机孔 | ✅ 正常（插入后可能显示为「耳机端口」/「线路输出」） |
| 前面板右侧 3.5 mm 耳麦孔 | ✅ 输出正常；组合耳麦麦克风可录入 |
| 语音备忘录录音（耳麦） | ✅ 正常 |
| 系统「声音 → 输入」 | 可看到「内建线路输入」（2 通道，44.1 kHz）及耳麦输入 |
| AirPods Pro 输出/输入 | ✅ 48 kHz A2DP 输出、HFP 输入 |
| **内置麦克风 + Siri** | ❌ Siri 提示无法使用麦克风；AirPods Pro 麦克风下 Siri 正常 |

### 输出设备命名说明

插入不同接口时，系统可能将设备显示为「内建输出」「内建线路输出」「耳机端口」等。实测中以下组合可用：

- 选「内建输出」：内置扬声器/机箱扬声器发声。
- 选「线路输出」：前面板左侧耳机孔发声；未插耳机时无声属正常。
- 右耳麦孔插入耳麦时，输出设备可能自动切换为「耳机端口」。

## Siri 与内置麦克风

这是当前方案的已知限制：SimpleHDA 下内置麦克风可供普通录音应用使用，但 Siri 无法识别该输入路径。可行替代：

1. 连接 **AirPods Pro**（同时作为麦克风，实测可正常唤醒、识别与回答天气）。
2. 使用外接 USB 麦克风或带麦克风的耳机。
3. 等待 SimpleHDA 后续版本或 AppleHDA 路径修复；升级 macOS 前先确认兼容性。

## 排查

```bash
# 确认 SimpleHDA 已加载、AppleALC 未加载
kextstat | grep -iE 'SimpleHDA|AppleALC'

# 查看当前音频设备
system_profiler SPAudioDataType
```

如果系统更新后无声：

1. 检查 `SimpleHDA` 是否加载；确认 `config.plist → Kernel → Add` 中 AppleALC 仍为 `Enabled = false`。
2. 确认 `DeviceProperties` 中音频路径 `layout-id = 14000000` 仍在。
3. 重启后先测试内置输出与耳机孔；若只有部分接口异常，多为插拔状态与设备名切换问题，重新选择输出设备即可。
4. 不要随意更换 `layout-id`（21 等其他 layout 在本机测试中曾出现接口切换不稳定）。

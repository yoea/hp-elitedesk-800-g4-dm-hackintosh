# 08 · 变更记录

## 2026-12-30 · 初始版本

- 导出当前可工作的 OpenCore EFI（OpenCore REL-106，macOS 26.7.5）。
- 对 `PlatformInfo → Generic` 做脱敏处理：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 全部替换为占位符。
- 新增硬件、OpenCore 配置、BIOS/安装、音频、无线/蓝牙、已知问题、测试与完成度、变更记录等文档。
- 新增 `scripts/check-privacy.sh`，用于提交前确认占位符未被真实三码覆盖，且文本中无 MAC/邮箱等个人信息。
- 当前工作状态：
  - 引导、睡眠唤醒、核显 HiDPI、SimpleHDA 音频输出/耳麦、I219LM7 有线、Intel AC9560 Wi-Fi + 蓝牙、AirPods Pro、Siri（AirPods 麦克风）正常。
  - AirPlay 音频接收可用：iPhone 音乐/抖音可输出到本机，延迟约 4 秒。
  - 无 AirDrop/Handoff/Universal Control 等 Continuity 功能。
  - 已知遗留：`shutdown_stall` 报告、内置麦克风 Siri 不可用、拔网线瞬间 AirPods 短暂卡顿、8 GB 内存偶发压力、Hardware UUID 与注入 SMBIOS UUID 不一致。

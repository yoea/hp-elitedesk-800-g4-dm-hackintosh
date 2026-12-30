# 05 · 无线网卡与蓝牙（Intel AC9560）

## 1. 硬件

- **Intel Wireless-AC 9560** CNVi 组合卡（Wi-Fi + Bluetooth 共板）
- Wi-Fi：802.11a/b/g/n/ac，2×2 MIMO，M.2 2230 CNVi 插槽
- 蓝牙：USB 传输，LMP 5.1
- 本机已安装 2 根天线（两根都工作，见下）

## 2. 驱动栈

| 组件 | 版本 | 作用 |
|---|---|---|
| AirportItlwm | 2.7.104 | Wi-Fi 原生 AirPort 界面，替代 itlwm + HeliPort |
| itlwm | 2.3.0 | 保留在 Kexts 文件夹但未加入 Kernel → Add，不加载 |
| IntelBluetoothFirmware | 2.5.0 | 上传 Intel 蓝牙固件 |
| IntelBTPatcher | 2.5.0 | 蓝牙补丁 |
| BlueToolFixup | 2.7.1 | macOS 蓝牙协议栈修补 |

`config.plist` 中 `ExtendBTFeatureFlags = false`，蓝牙 NVRAM 键：

- `bluetoothExternalDongleFailed = 00`
- `bluetoothInternalControllerInfo = 0000000000000000000000000000`

## 3. Wi-Fi 实测

通过 CoreWLAN 实测（关闭「专用 Wi-Fi 地址」后）：

| 项目 | 结果 |
|---|---|
| 频段 / 信道 | **5 GHz / 信道 40** |
| 频宽 | **160 MHz** |
| RSSI | **-38 dBm**（信号很强） |
| 协商速率 | **1732 Mbps**（2×2 MIMO，证明双天线均工作） |
| 网关延迟 | 1.5 ms 左右，0% 丢包 |
| 外网延迟 | 约 18–19 ms，0% 丢包 |
| 驱动 | `AirportItlwm 2.7.104`，固件 `46.4e1ceb39.0` |

### 驱动已知的“显示层”限制（不影响上网）

- 网卡 BSD 名通常是 **en2**，网络服务名初始显示为 **「Ethernet 2」**，可在系统设置 → 网络里手动重命名为「Wi-Fi」。
- `networksetup -getairportnetwork` 可能报「未与 AirPort 网络关联」。
- 系统信息里可能显示 `Status: Network Service Inactive`，而实际 `en2` 已拿到 IP 并可上网。
- 系统日志 `symptomsd` 中 RSSI/txRate 常显示 0，这是 AirportItlwm 未填充统计项导致，读真实链路请用 CoreWLAN。
- 没有 `awdl0` / `llw0` 接口（见下）。

### 专用 Wi-Fi 地址

关闭后 `en2` 使用网卡硬件 MAC，DHCP 地址更稳定。**修改「专用 Wi-Fi 地址」会导致 Wi-Fi 立即断开重连**，并可能连带触发组合卡的蓝牙协议栈重启；本机曾在一次切换后遇到 `bluetoothd` 崩溃（见第 6 节）。网络稳定后，如非必要不必反复切换该选项。

## 4. 蓝牙实测

- 控制器状态：On，服务集 `HFP AVRCP A2DP HID Braille LEA AACP GATT SerialPort`
- `system_profiler` 可能显示 `Chipset: THIRD_PARTY_DONGLE`、`Firmware Version: v256 c256`，属于第三方驱动的显示特征，不影响功能
- AirPods Pro 连接正常：
  - A2DP 音频输出 48 kHz
  - 左右耳与充电盒电量正常显示
  - HFP 麦克风 + Siri 可正常使用（问天气可正确回答）
  - 连接 RSSI 约 -56 ~ -64 dBm
- 日志中有少量非致命报错（`Failed to read BT clock`、部分 GATT/LE 扫描过滤错误），目前未影响音频、电量与 Siri

## 5. 不支持的功能（硬件/驱动限制）

系统没有 AWDL（Apple Wireless Direct Link）接口，因此以下 Continuity 功能**不可用**：

- 隔空投送 AirDrop
- 接力 Handoff
- 通用控制 Universal Control
- 随航 Sidecar
- Apple Watch 解锁
- iPhone 镜像 iPhone Mirroring

### AirPlay 音频接收（可用）

实测 iPhone 播放音乐、刷抖音时，可在音频输出中选择本机 Mac mini 作为 AirPlay 输出设备，声音正常播放；**延迟约 4 秒**。因此 AirPlay 音频接收端是**可用**的（不需要 AWDL）。

说明：

- **从 Mac 发送 AirPlay** 到 Apple TV / HomePod 走局域网，同样可用。
- AirPlay 视频镜像/投屏到本机未经完整测试；至少音频接收正常。
- 增加天线只能提升信号质量，**无法补齐 AWDL**。
- 如确实需要 AirDrop/Handoff/Universal Control 等 Continuity 功能，可考虑更换 macOS 原生支持的 Broadcom 无线网卡（如 M.2 2230 的 BCM94360NG 一类），换卡后通常不再需要 AirportItlwm 与 Intel 蓝牙三件套；购买前请确认插槽、天线接口与 macOS 版本兼容性。

## 6. 已知事件：关闭「专用 Wi-Fi 地址」后蓝牙无法打开

**时间**：2026-12-30 14:04–14:07，重启后恢复。

### 现象

关闭「专用 Wi-Fi 地址」后 Wi-Fi 重连，AirPods 断开；随后控制中心蓝牙开关一直转圈/打不开。

### 日志结论

1. 14:04:54 Wi-Fi 重连，组合卡复位，`bluetoothd`（pid 162）退出。
2. 14:04:54–14:04:55 内核日志出现 APFS 压缩数据校验失败：

   ```text
   decmpfs_pagein_compressed: Verification failed with error 94 ...
   apfs_announce_hash_mismatch: Data hash mismatch for 16384 bytes ... inode ... (bluetoothd)
   apfs_pagein: disk1s4 ... file size 0 error 94 (bluetoothd)
   ```

3. 新启动的 `bluetoothd` 读取 `/usr/sbin/bluetoothd` 的压缩代码页时反复返回 `EBADMSG (94)`，进程以 **SIGBUS / EXC_BAD_ACCESS (KERN_MEMORY_ERROR)** 崩溃。
4. launchd 每次拉起都崩溃，5 次后报 `Process crashed: bluetoothd. Too many corpses being created.` 并停止重启，于是蓝牙开关无响应。
5. **重启后**内存缓存清空，`bluetoothd` 从磁盘重新读取正常，蓝牙和 AirPods 恢复；此后无同类报错。

### 进一步发现

当日 05:06 的系统日志也有同一条 inode 的 `apfs_pagein` 报错（当时是 `XProtectRemediatorToyDrop` 读取同一文件失败）。也就是说，问题本质是**系统卷上 `/usr/sbin/bluetoothd` 的压缩块（或读取/缓存路径）出现校验不一致**，Wi-Fi 切换只是触发 `bluetoothd` 重启并踩到该代码页，并非 Wi-Fi/蓝牙驱动本身损坏。

### 建议

- 这不是每次改设置都会复现的必现问题：当前 Wi-Fi（硬件 MAC）与蓝牙均正常，**无需回滚设置**。
- 如果再次出现「蓝牙开关打不开 / 转圈」：先重启；多数情况可恢复。若重启后仍异常，检查：
  ```bash
  ls -lt /Library/Logs/DiagnosticReports | grep bluetoothd
  log show --last 10m --predicate 'eventMessage CONTAINS "apfs_pagein" OR eventMessage CONTAINS "hash mismatch"'
  ```
- 建议在方便时运行「磁盘工具 → 急救」检查内置 NVMe/APFS 容器，并保持重要数据备份。
- 若此错误频繁复现，需考虑重装/更新 macOS 以重写系统卷，或排查内存/NVMe 稳定性。

## 7. AirPods 拔网线后短暂卡顿

### 现象

插着网线时 AirPods Pro 播放正常；拔掉网线后出现卡顿，切换一次输出设备再切回 AirPods 即恢复正常。

### 分析

- 故障时 Wi-Fi 为 5 GHz 信道 40、160 MHz、RSSI -38 dBm、速率 1732 Mbps，**不是信号弱，也不是 2.4 GHz Wi-Fi 干扰**。
- 卡顿仅在默认路由从有线 `en0` 切到无线 `en2` 的瞬间出现，且切换输出即恢复，属于网络切换+BFS/组合卡共存导致的 A2DP 缓冲/路由瞬时异常。

### 可尝试（非必须）

1. 路由器 5 GHz 频宽从 160 MHz 改为 80 MHz，并尽量选择非 DFS 信道（36–48 组合）。
2. 关闭 Wi-Fi 的「限制 IP 地址跟踪」；固定「专用 Wi-Fi 地址」（注意见第 6 节，不要反复切换）。
3. 关闭 iPhone 上 AirPods 的自动切换，减少 BLE/连接竞争。
4. 工作台式机保持网线插入可完全规避；或在拔线后切换一次输出设备。

# 动迹海报 (WorkoutPoster)

Apple Watch + iPhone 双端应用：在手表上选择运动记录，在 iPhone 上生成精美运动报告海报并分享到社交平台。

## 功能

- **单次运动海报**：运动类型、时长、距离、卡路里、心率、GPS 轨迹地图
- **周报 / 月报海报**：累计数据、运动类型分布、最佳单次亮点
- **Apple Watch**：浏览最近运动、一键触发生成海报
- **表盘复杂功能**：显示今日累计运动时长
- **分享**：通过系统分享面板发送到微信、小红书、相册等

## 环境要求

- macOS 12+，Xcode 15+
- iOS 17+，watchOS 10+
- Apple Developer 账号（HealthKit 真机调试）
- iPhone + Apple Watch 真机

## 打开项目

```bash
cd WorkoutPoster
open WorkoutPoster.xcodeproj
```

若 `WorkoutPoster.xcodeproj` 不存在，可用 XcodeGen 生成：

```bash
# 安装 XcodeGen 后
xcodegen generate
```

## Xcode 配置

1. 在 **Signing & Capabilities** 中为 iOS / watchOS Target 选择你的 Team
2. 确认已启用 **HealthKit** capability
3. 将 Bundle ID 改为你自己的（默认 `com.fitposter.*`）
4. 选择 iPhone 真机，运行 `WorkoutPoster` scheme（会同时安装 Watch App）

## 使用流程

1. 首次启动允许「健康」数据读取权限
2. **iPhone**：在「运动」页选择记录 → 生成海报 → 分享
3. **Apple Watch**：选择运动 →「生成海报」→ iPhone 自动渲染并弹出分享面板
4. **设置**：切换海报比例（1:1 / 9:16）和主题（深色 / 浅色 / 渐变）

## 项目结构

```
WorkoutPoster/
├── WorkoutPoster/           # iOS 主应用（海报渲染、分享）
├── WorkoutPosterWatch/      # watchOS 应用 + 表盘复杂功能
├── WorkoutPosterShared/     # 共享模型、HealthKit、WatchConnectivity
└── project.yml              # XcodeGen 工程定义
```

## 隐私说明

所有健康数据仅在本地处理，用于生成海报，不会上传到服务器。提交 App Store 时请在审核备注中说明 HealthKit 用途。

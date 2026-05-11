# 护苗AI卫士 - 儿童网络保护AI家长端

一个专注于隐私保护的儿童网络保护应用，采用本地AI推理，支持多平台部署。

## 🌟 核心特性

### 隐私优先设计
- **本地AI处理**: 所有内容分析在设备本地完成，数据不离开设备
- **数据最小化**: 只记录风险事件，不记录完整行为
- **家长主权**: 所有数据由家长完全掌控，可随时导出/删除
- **透明可审计**: 家长可查看AI判断逻辑

### 智能保护
- 多维度风险识别（文本、图像、行为模式）
- 个性化保护策略（基于孩子年龄和成长阶段）
- 实时威胁检测与预警
- 使用时长管理与健康提醒

## 📱 支持平台

| 平台 | 状态 | 最低版本 | 说明 |
|------|------|---------|------|
| Android | ✅ 已支持 | Android 5.0+ | 支持手机、平板 |
| HarmonyOS | ✅ 已支持 | HarmonyOS 2.0+ | 华为鸿蒙系统 |
| iOS | 🔄 开发中 | iOS 12.0+ | 即将支持 |
| Windows | ✅ 已支持 | Windows 10+ | PC桌面端 |
| macOS | ✅ 已支持 | macOS 10.14+ | Mac桌面端 |
| Linux | ✅ 已支持 | Ubuntu 20.04+ | Linux桌面端 |

## 🏗️ 技术架构

```
lib/
├── core/                    # 核心配置
│   ├── constants/           # 应用常量
│   ├── theme/              # 主题配置
│   ├── platform/           # 平台适配层
│   └── utils/              # 工具类（响应式布局）
├── data/                    # 数据层
│   ├── models/             # 数据模型
│   ├── repositories/      # 数据仓库
│   └── services/           # 业务服务
├── presentation/            # 表现层
│   ├── blocs/              # 状态管理
│   ├── screens/            # 页面
│   │   ├── dashboard/      # 移动端仪表盘
│   │   ├── desktop/        # PC端页面
│   │   ├── settings/       # 设置页面
│   │   └── onboarding/    # 引导向导
│   └── widgets/           # 通用组件
└── di/                     # 依赖注入
```

## 🔧 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.x |
| 状态管理 | flutter_bloc |
| 本地存储 | Hive + SQLite |
| 安全存储 | flutter_secure_storage |
| 加密 | AES-256 |
| 图表 | fl_chart |
| 跨平台适配 | 自适应布局组件 |

## 📦 构建说明

### Android

```bash
# 开发版本
flutter build apk --debug

# 发布版本
flutter build apk --release

# 生成bundle
flutter build appbundle --release
```

### HarmonyOS (鸿蒙)

```bash
# 使用Flutter编译鸿蒙应用
flutter build hap --release
```

### iOS

```bash
# 开发版本
flutter build ios --debug

# 发布版本
flutter build ios --release
```

### Windows

```bash
# 开发版本
flutter run -d windows

# 发布版本
flutter build windows --release
```

### macOS

```bash
# 开发版本
flutter run -d macos

# 发布版本
flutter build macos --release
```

### Linux

```bash
# 开发版本
flutter run -d linux

# 发布版本
flutter build linux --release
```

## 🎨 响应式设计

应用支持从手机到桌面的全尺寸屏幕适配：

- **手机 (< 600px)**: 底部导航栏 + 单列布局
- **平板 (600-1200px)**: 侧边导航 + 双列布局
- **桌面 (> 1200px)**: 完整侧边栏 + 多列布局

### 响应式组件

```dart
// 使用响应式布局组件
ResponsiveLayout(
  mobile: MobileDashboard(),
  tablet: TabletDashboard(),
  desktop: DesktopDashboard(),
)

// 使用响应式助手
if (ResponsiveHelper.isDesktop(context)) {
  return DesktopLayout();
}
```

## 🔐 平台特性

### Android
- 使用 Android Keystore 存储敏感数据
- 支持多用户配置文件
- WorkManager 后台任务调度
- NetworkSecurityConfig 安全配置

### HarmonyOS
- 适配华为 HMS Core
- 支持鸿蒙分布式能力
- 使用鸿蒙安全存储
- 适配原子化服务

### Desktop (Windows/macOS/Linux)
- 使用 Keychain/Windows Credential Manager 存储
- 窗口管理（大小、位置、全屏）
- 原生菜单栏集成
- 系统通知

## 🛡️ 保护模式

| 模式 | 适用年龄 | 特点 |
|------|---------|------|
| 严格模式 | 6岁以下 | 全方位守护，仅允许教育类应用 |
| 适中模式 | 7-12岁 | 平衡模式，允许部分娱乐应用 |
| 成长模式 | 13岁以上 | 自主管理，培养自律能力 |

## 📊 风险类别

- 色情内容
- 暴力内容
- 赌博内容
- 网络欺凌
- 诈骗信息
- 深度伪造
- 不良内容

## 🔧 开发指南

### 环境要求

- Flutter SDK 3.16+
- Dart SDK 3.16+
- Android Studio / VS Code
- Xcode (iOS开发)
- DevEco Studio (鸿蒙开发)

### 添加新平台支持

1. 在 `lib/core/platform/` 添加平台适配器
2. 在 `pubspec.yaml` 添加条件依赖
3. 更新 `main.dart` 平台检测逻辑

### 添加新功能模块

1. 在 `data/models/` 添加数据模型
2. 在 `data/services/` 添加服务类
3. 在 `presentation/blocs/` 添加状态管理
4. 在 `presentation/screens/` 添加页面
5. 添加响应式布局支持

## 📄 许可证

MIT License

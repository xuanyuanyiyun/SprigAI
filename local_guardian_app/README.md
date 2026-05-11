# 护苗AI卫士 - 儿童网络保护AI家长端

一个专注于隐私保护的儿童网络保护应用，采用本地AI推理，确保数据安全。

## 核心特性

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

## 技术架构

```
lib/
├── core/               # 核心配置与主题
│   ├── constants/      # 应用常量
│   └── theme/          # 主题配置
├── data/               # 数据层
│   ├── models/         # 数据模型
│   ├── repositories/   # 数据仓库
│   └── services/       # 业务服务
├── domain/             # 领域层
├── presentation/       # 表现层
│   ├── blocs/          # 状态管理
│   ├── screens/         # 页面
│   └── widgets/        # 组件
└── di/                 # 依赖注入
```

## 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.x |
| 状态管理 | flutter_bloc |
| 本地存储 | Hive + SQLite |
| 安全存储 | flutter_secure_storage |
| 加密 | AES-256 |
| 图表 | fl_chart |

## 快速开始

### 环境要求
- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / Xcode

### 安装步骤

```bash
# 1. 克隆项目
git clone <repository-url>
cd local_guardian_app

# 2. 安装依赖
flutter pub get

# 3. 运行应用
flutter run
```

### 构建发布版本

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 项目结构说明

### 数据模型
- `ChildProfile`: 孩子信息档案
- `RiskEvent`: 风险事件记录
- `UsageStats`: 使用统计数据
- `FamilyPolicy`: 家庭保护策略

### 核心服务
- `LocalAIService`: 本地AI风险分析
- `EncryptionService`: 数据加密服务
- `SyncService`: 数据同步服务

### BLoC模块
- `DashboardBloc`: 仪表盘状态管理
- `SettingsBloc`: 设置状态管理
- `ChildrenBloc`: 孩子信息管理

## 保护模式

| 模式 | 适用年龄 | 特点 |
|------|---------|------|
| 严格模式 | 6岁以下 | 全方位守护，仅允许教育类应用 |
| 适中模式 | 7-12岁 | 平衡模式，允许部分娱乐应用 |
| 成长模式 | 13岁以上 | 自主管理，培养自律能力 |

## 风险类别

- 色情内容
- 暴力内容
- 赌博内容
- 网络欺凌
- 诈骗信息
- 深度伪造
- 不良内容

## 隐私保护机制

1. **端侧AI推理**: 使用ONNX Runtime在设备本地运行AI模型
2. **差分隐私**: 联邦学习框架保护用户隐私
3. **数据加密**: AES-256-GCM加密本地数据
4. **安全存储**: 使用Keychain(ios)/Keystore(Android)

## 开发路线图

### Phase 1: MVP (当前)
- 基础架构搭建
- 核心AI引擎
- 仪表盘界面
- 风险事件管理

### Phase 2: 功能完善
- 多模态识别（图像、视频）
- 高级行为分析
- iOS/Android原生集成
- 联邦学习实现

### Phase 3: 产品化
- 专用硬件设备
- 企业级部署方案
- 第三方集成API
- 多语言支持

## 许可证

MIT License

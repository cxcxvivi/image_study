# iOS 构建完整指南

## 📱 你现在拥有

### 已配置的文件

1. ✅ **codemagic.yaml** - 自动构建配置
   - iOS 构建工作流
   - Android 构建工作流
   - 自动触发规则

2. ✅ **ios/Runner/Info.plist** - iOS 应用信息
   - 应用名称：PictureStudy
   - 照片库权限配置
   - 支持 iOS 11.0+

3. ✅ **pubspec.yaml** - Flutter 依赖
   - 所有必要的包已配置
   - iOS 兼容性已验证

---

## 🚀 立即开始（3步）

### 第1步：推送到 GitHub

```bash
cd e:\bin\cursor_project\image_study
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/你的用户名/image_study.git
git push -u origin main
```

### 第2步：注册 Codemagic

访问 https://codemagic.io，用 GitHub 账号登录

### 第3步：添加项目

1. 点击 "Add application"
2. 选择 `image_study` 仓库
3. 点击 "Set up build"
4. 选择 "iOS Build" 工作流
5. 点击 "Start new build"

---

## 📥 获取 IPA 文件

### 构建完成后

1. 登录 Codemagic
2. 点击 "iOS Build"
3. 点击最新的构建
4. 点击 "Artifacts"
5. 下载 `app.ipa`

---

## 📲 安装到 iPhone

### 方法1：Diawi（最简单，推荐）

```
1. 访问 https://www.diawi.com
2. 上传 app.ipa
3. 获取下载链接
4. 在 iPhone 上打开链接
5. 点击 "Install"
```

### 方法2：TestFlight（官方方式）

```
1. 注册 Apple Developer ($99/年)
2. 上传 IPA 到 App Store Connect
3. 邀请测试用户
4. 用户通过 TestFlight 安装
```

### 方法3：借用 Mac

```
1. 在 Mac 上下载 Xcode
2. 连接 iPhone
3. 打开 app.ipa
4. 点击 "Install"
```

---

## 🔄 工作流程

### 每次更新应用

```
1. 修改代码
   ↓
2. 提交并推送到 GitHub
   git add .
   git commit -m "Update message"
   git push
   ↓
3. Codemagic 自动构建
   ↓
4. 下载 IPA 文件
   ↓
5. 分享给用户
```

---

## 📊 构建配置详情

### iOS 构建工作流

```yaml
workflows:
  ios-workflow:
    name: iOS Build
    environment:
      flutter: stable
      xcode: latest
    scripts:
      - flutter packages pub get
      - flutter build ios --release --no-codesign
      - 创建 IPA 文件
    artifacts:
      - app.ipa
      - Runner.app
```

### 自动触发规则

```yaml
triggering:
  events:
    - push              # 推送代码时构建
    - pull_request      # 创建 PR 时构建
  branch:
    include_patterns:
      - main            # 只在 main 分支构建
      - develop
```

---

## 🎯 应用信息

| 项目 | 值 |
|------|-----|
| 应用名称 | PictureStudy |
| 包名 | com.example.picture_study |
| 最低 iOS 版本 | 11.0 |
| 支持设备 | iPhone, iPad |
| 构建类型 | Release（优化版本） |

---

## ✨ 功能特性

### 已实现的功能

- ✅ 图片导入和管理
- ✅ 图片查看和编辑
- ✅ 涂鸦功能
- ✅ 标记和筛选
- ✅ 数据持久化
- ✅ 权限管理

### iOS 特定配置

- ✅ 照片库访问权限
- ✅ 照片保存权限
- ✅ 应用图标配置
- ✅ 启动屏幕配置

---

## 🔧 故障排除

### 构建失败

**检查步骤**：
1. 查看 Codemagic 构建日志
2. 检查 Flutter 版本兼容性
3. 验证依赖包支持 iOS
4. 检查 Info.plist 配置

**常见错误**：
- Pod install 失败 → 清理 Pods 文件夹
- Flutter 版本不匹配 → 更新 Flutter
- 依赖问题 → 运行 `flutter pub get`

### IPA 安装失败

**检查步骤**：
1. 确认 iPhone iOS 版本 ≥ 11.0
2. 检查 iPhone 存储空间
3. 尝试使用 Diawi 重新安装
4. 检查 Apple ID 信息

---

## 📞 获取帮助

### Codemagic 文档
- https://docs.codemagic.io

### Flutter iOS 文档
- https://flutter.dev/docs/deployment/ios

### 常见问题
- https://codemagic.io/faq

---

## 🎉 总结

你现在可以：

1. ✅ **自动构建** iOS 应用
2. ✅ **下载** IPA 文件
3. ✅ **分享** 给 iPhone 用户
4. ✅ **测试** 应用功能
5. ✅ **迭代** 更新应用

无需 Mac 电脑，完全在云端完成！

---

## 📝 下一步

1. 推送项目到 GitHub
2. 注册 Codemagic
3. 添加项目
4. 开始构建
5. 下载 IPA
6. 分享给用户

**预计时间**：15-20 分钟

---

祝你成功！🚀

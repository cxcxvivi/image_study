# Codemagic 自动构建配置指南

## 📋 准备工作

### 1. 确保项目已上传到 Git

```bash
cd e:\bin\cursor_project\image_study
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/你的用户名/image_study.git
git push -u origin main
```

支持的 Git 平台：
- GitHub
- GitLab
- Bitbucket

---

## 🚀 Codemagic 配置步骤

### 步骤1：注册 Codemagic

1. 访问 https://codemagic.io
2. 点击 "Sign Up"
3. 选择 GitHub/GitLab/Bitbucket 登录
4. 授权访问你的仓库

### 步骤2：添加项目

1. 登录 Codemagic
2. 点击 "Add application"
3. 选择你的 `image_study` 仓库
4. 点击 "Set up build"

### 步骤3：配置已完成

项目已包含 `codemagic.yaml` 配置文件，Codemagic 会自动识别：

```yaml
workflows:
  ios-workflow:    # iOS 构建
  android-workflow: # Android 构建
```

---

## 📱 iOS 构建配置

### 配置文件位置
```
image_study/
├── codemagic.yaml          ← 构建配置
├── ios/
│   ├── Runner/
│   │   ├── Info.plist      ← 应用信息
│   │   └── GeneratedPluginRegistrant.swift
│   └── Podfile             ← 依赖管理
└── pubspec.yaml
```

### Info.plist 配置

已在 `ios/Runner/Info.plist` 中配置的权限：

```xml
<!-- 照片库访问权限 -->
<key>NSPhotoLibraryUsageDescription</key>
<string>需要访问照片库以导入图片</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>需要保存图片到照片库</string>
```

### 验证 iOS 配置

```bash
cd e:\bin\cursor_project\image_study
flutter pub get
flutter build ios --release --no-codesign
```

---

## 🔧 构建流程

### iOS 构建流程

```
1. 获取 Flutter 依赖
   ↓
2. 构建 iOS 应用
   ↓
3. 创建 IPA 文件
   ↓
4. 上传到 Codemagic
   ↓
5. 下载 IPA 文件
```

### 生成的文件

- **app.ipa** - 可安装的 iOS 应用
- **Runner.app** - iOS 应用包

---

## 📥 下载 IPA 文件

### 方法1：从 Codemagic 下载

1. 登录 Codemagic
2. 选择 "iOS Build" 工作流
3. 点击最新的构建
4. 点击 "Artifacts"
5. 下载 `app.ipa`

### 方法2：使用 API 下载

```bash
# 获取构建列表
curl -H "x-apikey: YOUR_API_KEY" \
  https://api.codemagic.io/builds

# 下载 IPA
curl -H "x-apikey: YOUR_API_KEY" \
  https://api.codemagic.io/artifacts/BUILD_ID/app.ipa \
  -o app.ipa
```

---

## 📲 安装 IPA 到 iPhone

### 方法1：使用 Xcode（推荐）

```bash
# 需要 Mac 电脑
open app.ipa
# 或
xcode-select --install
xcrun simctl install booted app.ipa
```

### 方法2：使用 Apple Configurator 2

1. 在 Mac 上下载 Apple Configurator 2
2. 连接 iPhone
3. 拖拽 IPA 文件到应用

### 方法3：使用 TestFlight（推荐）

1. 上传 IPA 到 App Store Connect
2. 通过 TestFlight 分发
3. 用户可以直接安装

### 方法4：使用 Diawi（在线工具）

1. 访问 https://www.diawi.com
2. 上传 IPA 文件
3. 获取下载链接
4. 分享给用户

---

## 🔑 获取 API Key

### 在 Codemagic 中获取 API Key

1. 登录 Codemagic
2. 点击右上角头像 → "Account settings"
3. 点击 "API keys"
4. 点击 "Create new key"
5. 复制 API Key

---

## 🔄 自动构建触发

### 配置自动构建

编辑 `codemagic.yaml`：

```yaml
triggering:
  events:
    - push          # 推送代码时构建
    - pull_request  # 创建 PR 时构建
  branch:
    include_patterns:
      - main        # 只在 main 分支构建
      - develop
```

### 手动触发构建

1. 登录 Codemagic
2. 选择工作流
3. 点击 "Start new build"
4. 选择分支
5. 点击 "Build"

---

## 📊 构建状态

### 查看构建日志

1. 登录 Codemagic
2. 选择工作流
3. 点击构建
4. 查看 "Build log"

### 常见问题

#### 构建失败：Pod install 错误
```bash
# 解决方案
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
```

#### 构建失败：Flutter 版本不匹配
```bash
# 检查 Flutter 版本
flutter --version

# 更新 Flutter
flutter upgrade
```

#### 构建失败：依赖问题
```bash
# 清理并重新获取依赖
flutter clean
flutter pub get
```

---

## 🎯 完整流程总结

### 第一次设置

1. ✅ 项目已上传到 Git
2. ✅ `codemagic.yaml` 已配置
3. ✅ `Info.plist` 已配置
4. 📝 注册 Codemagic 账号
5. 📝 添加项目到 Codemagic
6. 📝 触发第一次构建
7. 📝 下载 IPA 文件

### 后续使用

1. 修改代码
2. 推送到 Git
3. Codemagic 自动构建
4. 下载 IPA 文件
5. 分发给用户

---

## 📝 项目文件清单

已准备的文件：

- ✅ `codemagic.yaml` - 构建配置
- ✅ `ios/Runner/Info.plist` - iOS 应用信息
- ✅ `pubspec.yaml` - Flutter 依赖
- ✅ `lib/` - 应用源代码

---

## 🚀 下一步

### 立即开始

1. **推送项目到 Git**
   ```bash
   git push origin main
   ```

2. **访问 Codemagic**
   - https://codemagic.io

3. **添加项目**
   - 选择你的 GitHub 仓库
   - 授权访问

4. **开始构建**
   - Codemagic 会自动识别 `codemagic.yaml`
   - 点击 "Start new build"

5. **下载 IPA**
   - 构建完成后下载 `app.ipa`

---

## 💡 提示

- 📱 IPA 文件可以通过 TestFlight 分发给 iPhone 用户
- 🔄 每次推送代码都会自动构建
- 📊 可以在 Codemagic 查看构建历史和日志
- 🎯 免费版本每月有 500 分钟构建时间

---

现在你可以开始使用 Codemagic 了！🎉

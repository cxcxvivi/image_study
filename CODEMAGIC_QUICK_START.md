# Codemagic 快速开始（5分钟）

## 🎯 目标
将你的 Flutter 项目上传到 Codemagic，自动构建 iOS IPA 文件

## ⚡ 快速步骤

### 步骤1：推送项目到 GitHub（2分钟）

```bash
cd e:\bin\cursor_project\image_study

# 初始化 Git（如果还没有）
git init

# 添加所有文件
git add .

# 提交
git commit -m "Initial commit - PictureStudy app"

# 添加远程仓库（替换为你的 GitHub 仓库）
git remote add origin https://github.com/你的用户名/image_study.git

# 推送到 GitHub
git branch -M main
git push -u origin main
```

### 步骤2：注册 Codemagic（1分钟）

1. 访问 https://codemagic.io
2. 点击 "Sign Up"
3. 选择 "GitHub" 登录
4. 授权 Codemagic 访问你的 GitHub

### 步骤3：添加项目（1分钟）

1. 登录 Codemagic
2. 点击 "Add application"
3. 选择 `image_study` 仓库
4. 点击 "Set up build"

### 步骤4：开始构建（1分钟）

1. Codemagic 会自动识别 `codemagic.yaml`
2. 选择 "iOS Build" 工作流
3. 点击 "Start new build"
4. 等待构建完成（约 10-15 分钟）

### 步骤5：下载 IPA（1分钟）

1. 构建完成后，点击构建
2. 点击 "Artifacts"
3. 下载 `app.ipa` 文件

---

## 📱 安装到 iPhone

### 方法1：使用 Diawi（推荐，无需 Mac）

1. 访问 https://www.diawi.com
2. 上传 `app.ipa` 文件
3. 获取下载链接
4. 在 iPhone 上打开链接
5. 点击 "Install"

### 方法2：使用 TestFlight（需要 Apple ID）

1. 访问 https://appstoreconnect.apple.com
2. 创建应用
3. 上传 IPA 文件
4. 邀请测试用户
5. 用户通过 TestFlight 安装

### 方法3：借用 Mac

1. 在 Mac 上下载 Xcode
2. 连接 iPhone
3. 打开 `app.ipa`
4. 点击 "Install"

---

## 🔍 检查构建状态

### 在 Codemagic 查看

1. 登录 Codemagic
2. 选择 "iOS Build"
3. 查看最新构建
4. 点击查看详细日志

### 常见状态

- 🟡 **Queued** - 等待中
- 🔵 **Building** - 正在构建
- 🟢 **Success** - 构建成功
- 🔴 **Failed** - 构建失败

---

## ❓ 常见问题

### Q: 构建失败怎么办？

A: 查看构建日志：
1. 点击失败的构建
2. 点击 "Build log"
3. 查看错误信息
4. 修复问题后重新推送代码

### Q: 如何自动构建？

A: 已配置自动构建：
- 每次推送代码到 main 分支时自动构建
- 创建 Pull Request 时也会构建

### Q: IPA 文件在哪里下载？

A: 
1. 登录 Codemagic
2. 选择构建
3. 点击 "Artifacts"
4. 下载 `app.ipa`

### Q: 如何分享给朋友测试？

A: 使用 Diawi：
1. 上传 IPA 到 https://www.diawi.com
2. 获取下载链接
3. 分享链接给朋友
4. 朋友在 iPhone 上打开链接安装

---

## 📊 项目信息

- **应用名称**: PictureStudy
- **包名**: com.example.picture_study
- **支持平台**: iOS 11.0+, Android 5.0+

---

## 🎉 完成！

现在你可以：
- ✅ 自动构建 iOS 应用
- ✅ 下载 IPA 文件
- ✅ 分享给 iPhone 用户测试
- ✅ 每次推送代码都自动构建

---

## 📞 需要帮助？

如果构建失败，请提供：
1. 构建日志（从 Codemagic 复制）
2. 错误信息
3. 你的 Flutter 版本（`flutter --version`）

我会帮你解决！

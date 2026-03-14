# PictureStudy 运行指南

## 问题已解决 ✅

已修复 "Build failed due to use of deleted Android v1 embedding" 错误。

### 修复内容：

1. ✅ 重新生成了完整的 Android 和 iOS 平台文件
2. ✅ 配置了正确的 AndroidManifest.xml（包含权限声明）
3. ✅ 设置了 minSdk = 21（Android 5.0+）
4. ✅ 配置了 iOS Info.plist（包含照片权限描述）

## 运行应用

### 方法 1：使用命令行

```bash
cd e:\bin\cursor_project\image_study
flutter run -d emulator-5556
```

### 方法 2：使用批处理文件

双击运行 `run_app.bat` 文件

### 方法 3：在 IDE 中运行

1. 在 VS Code 或 Android Studio 中打开项目
2. 选择设备 emulator-5556
3. 按 F5 或点击运行按钮

## 项目配置

### Android 配置
- **minSdk**: 21 (Android 5.0+)
- **targetSdk**: 自动（最新）
- **权限**: 
  - READ_EXTERNAL_STORAGE
  - WRITE_EXTERNAL_STORAGE
  - READ_MEDIA_IMAGES (Android 13+)

### iOS 配置
- **最低版本**: iOS 12.0+
- **权限描述**:
  - NSPhotoLibraryUsageDescription
  - NSPhotoLibraryAddUsageDescription

## 首次运行注意事项

1. 确保模拟器 emulator-5556 正在运行
2. 首次构建可能需要几分钟时间
3. 应用启动后会请求照片访问权限
4. 授予权限后即可正常使用所有功能

## 如果仍有问题

### 清理并重新构建

```bash
cd e:\bin\cursor_project\image_study
flutter clean
flutter pub get
flutter run -d emulator-5556
```

### 检查设备连接

```bash
flutter devices
```

### 查看详细日志

```bash
flutter run -d emulator-5556 -v
```

## 功能测试清单

- [ ] 导入图片（需要授予权限）
- [ ] 查看图片（次数自动增加）
- [ ] 添加标记
- [ ] 使用快标
- [ ] 筛选图片（按次数/标记）
- [ ] 批量删除
- [ ] 标记管理
- [ ] 图片旋转
- [ ] 左右滑动切换

祝使用愉快！🎉

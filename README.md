# PictureStudy - 图片学习应用

一款基于 Flutter 开发的跨平台（Android / iOS）图片学习管理应用。

## 功能特性

### 核心功能 (P0)
- ✅ **权限管理**: 动态请求照片访问权限，适配 Android 和 iOS
- ✅ **图片导入**: 支持从系统相册多选导入图片
- ✅ **图片库展示**: 网格形式展示图片缩略图，显示查看次数和标记
- ✅ **查看次数统计**: 自动记录每张图片的打开次数
- ✅ **标记管理**: 添加、删除自定义标记
- ✅ **按次数筛选**: 支持大于等于、小于等于、等于条件筛选
- ✅ **批量删除**: 多选图片批量删除

### 重要功能 (P1)
- ✅ **快标功能**: 一键添加预设标记
- ✅ **按标记筛选**: 支持多标记筛选（或关系）
- ✅ **标记编辑**: 重命名和删除标记，自动同步所有图片
- ⚠️ **涂鸦功能**: 基础涂鸦画板（需进一步完善）

### 增强功能 (P2)
- ✅ **旋转功能**: 支持图片旋转查看
- ✅ **手势切换**: 左右滑动切换图片
- ✅ **快标设置**: 自定义快标内容

## 技术栈

- **框架**: Flutter 3.0+
- **状态管理**: Provider
- **数据库**: sqflite
- **图片处理**: image, image_picker, photo_view
- **权限管理**: permission_handler

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   ├── picture.dart         # 图片模型
│   ├── tag_info.dart        # 标记信息模型
│   └── filter_config.dart   # 筛选配置模型
├── database/                 # 数据库操作
│   └── database_helper.dart # 数据库帮助类
├── providers/                # 状态管理
│   └── app_provider.dart    # 应用状态管理
├── screens/                  # 页面
│   ├── picture_library_screen.dart      # 图片库主界面
│   ├── picture_viewer_screen.dart       # 图片查看器
│   └── tag_management_screen.dart       # 标记管理界面
├── widgets/                  # 组件
│   ├── picture_grid_item.dart  # 图片网格项
│   └── doodle_painter.dart     # 涂鸦画板
└── utils/                    # 工具类
    ├── image_helper.dart    # 图片处理工具
    └── permission_helper.dart # 权限处理工具
```

## 安装和运行

### 前置要求
- Flutter SDK 3.0 或更高版本
- Android Studio / Xcode（用于 Android / iOS 开发）

### 安装步骤

1. 克隆或下载项目到本地

2. 进入项目目录
```bash
cd image_study
```

3. 获取依赖
```bash
flutter pub get
```

4. 运行应用
```bash
# Android
flutter run

# iOS
flutter run
```

## 使用说明

### 导入图片
1. 点击右下角 "+" 按钮
2. 首次使用会请求照片访问权限
3. 从系统相册选择图片（支持多选）
4. 图片将被复制到应用私有目录

### 查看图片
1. 点击图片缩略图进入查看器
2. 查看次数自动 +1
3. 支持双指缩放、左右滑动切换
4. 点击旋转按钮旋转图片

### 管理标记
1. 在查看器中添加自定义标记
2. 点击"快标"按钮快速添加预设标记
3. 点击标记旁的删除按钮移除标记
4. 在标记管理界面统一管理所有标记

### 筛选图片
1. 点击顶部筛选按钮展开筛选面板
2. 设置查看次数条件
3. 选择标记进行筛选
4. 点击"清除筛选"恢复显示所有图片

### 批量操作
1. 长按图片进入编辑模式
2. 选择多张图片
3. 点击"删除"批量删除

## 权限说明

### Android
- `READ_EXTERNAL_STORAGE`: 读取照片
- `WRITE_EXTERNAL_STORAGE`: 写入照片（Android 12 以下）
- `READ_MEDIA_IMAGES`: 读取图片（Android 13+）

### iOS
- `NSPhotoLibraryUsageDescription`: 访问照片库
- `NSPhotoLibraryAddUsageDescription`: 保存照片到相册

## 注意事项

1. **数据存储**: 图片文件存储在应用私有目录，卸载应用会清除所有数据
2. **权限管理**: 首次使用需授予照片访问权限
3. **性能优化**: 大量图片时建议定期清理不需要的图片
4. **涂鸦功能**: 当前版本涂鸦功能为基础实现，后续版本将完善

## 开发计划

- [ ] 完善涂鸦功能（覆盖保存、另存为）
- [ ] 添加图片搜索功能
- [ ] 支持图片分组管理
- [ ] 添加数据导出/导入功能
- [ ] 优化大图加载性能
- [ ] 添加深色模式支持

## 许可证

MIT License

## 联系方式

如有问题或建议，欢迎反馈。

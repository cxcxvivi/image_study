# Gradle Settings 配置修复

## 问题原因

在 Gradle 8.x 中，`allprojects` 块不能在 `settings.gradle.kts` 中使用，必须使用 `dependencyResolutionManagement`。

## 已修复的配置

### android/settings.gradle.kts ✅

```kotlin
pluginManagement {
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        maven { url = uri("https://maven.aliyun.com/repository/gradle-plugin") }
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        google()
        mavenCentral()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.7.2" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}

rootProject.name = "picture_study"
include(":app")
```

### android/build.gradle.kts ✅

```kotlin
plugins {
    id("dev.flutter.flutter-gradle-plugin")
}

allprojects {
    repositories {
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        google()
        mavenCentral()
    }
}
```

## 运行步骤

### 推荐方式（完全清理）

**双击运行** `完全清理并启动.bat`

这个脚本会：
1. 清理 Flutter 缓存
2. 清理项目 Gradle 缓存
3. 清理全局 Gradle 缓存
4. 重新获取依赖
5. 启动应用

### 手动方式

```bash
cd e:\bin\cursor_project\image_study

# 清理 Flutter
flutter clean

# 清理 Gradle
cd android
rmdir /s /q .gradle
rmdir /s /q build
rmdir /s /q app\build
cd ..

# 清理全局 Gradle 缓存（可选）
rmdir /s /q "%USERPROFILE%\.gradle\caches"

# 获取依赖
flutter pub get

# 运行
flutter run -d emulator-5556
```

## 关键变化

1. **settings.gradle.kts**
   - ❌ 移除了 `allprojects` 块（不兼容 Gradle 8.x）
   - ✅ 使用 `dependencyResolutionManagement` 配置仓库
   - ✅ 设置 `repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)`

2. **build.gradle.kts**
   - ✅ 保留 `allprojects` 块（在这里是允许的）
   - ✅ 配置阿里云镜像加速

## 预计时间

- **首次运行**: 10-20 分钟（需要下载 Gradle 8.14 和所有依赖）
- **后续运行**: 2-5 分钟

## 成功标志

当看到以下信息时表示成功：
```
✓ Built build\app\outputs\flutter-apk\app-debug.apk
Installing build\app\outputs\flutter-apk\app.apk...
```

## 如果仍有问题

### 1. 检查 Gradle 版本
确保使用 Gradle 8.14：
```
android\gradle\wrapper\gradle-wrapper.properties
distributionUrl=https://mirrors.cloud.tencent.com/gradle/gradle-8.14-all.zip
```

### 2. 检查网络连接
确保可以访问阿里云镜像：
- https://maven.aliyun.com/repository/google
- https://maven.aliyun.com/repository/public

### 3. 使用详细日志
```bash
flutter run -d emulator-5556 -v
```

### 4. 检查 Android SDK
```bash
flutter doctor -v
```

## 常见错误

### 错误：Could not resolve all dependencies
**解决**：清理 Gradle 缓存，使用 `完全清理并启动.bat`

### 错误：Unresolved reference: allprojects
**解决**：已修复，`allprojects` 已从 settings.gradle.kts 移除

### 错误：Connection timeout
**解决**：已配置阿里云镜像，如果仍然超时，检查网络连接

祝运行成功！🚀

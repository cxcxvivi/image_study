# 网络问题解决方案

## 问题原因
Gradle 无法连接到 Google 服务器下载依赖，这在中国大陆很常见。

## 已配置的解决方案

### 1. Gradle 镜像配置 ✅

已配置以下文件使用国内镜像：

**android/build.gradle.kts** - 使用阿里云镜像
```kotlin
maven { url = uri("https://maven.aliyun.com/repository/google") }
maven { url = uri("https://maven.aliyun.com/repository/public") }
```

**android/settings.gradle.kts** - 使用阿里云镜像

**android/gradle/wrapper/gradle-wrapper.properties** - 使用腾讯云 Gradle 镜像
```
distributionUrl=https://mirrors.cloud.tencent.com/gradle/gradle-8.14-all.zip
```

**android/gradle.properties** - 优化 Gradle 性能
```
org.gradle.jvmargs=-Xmx4096m
org.gradle.parallel=true
org.gradle.caching=true
```

### 2. Flutter 镜像配置

#### 方法 1：使用批处理文件（推荐）

双击运行 `run_with_mirror.bat`，它会自动配置 Flutter 镜像并运行应用。

#### 方法 2：手动配置环境变量

在系统环境变量中添加：
```
PUB_HOSTED_URL=https://pub.flutter-io.cn
FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

#### 方法 3：临时配置（命令行）

```bash
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
cd e:\bin\cursor_project\image_study
flutter clean
flutter pub get
flutter run -d emulator-5556
```

## 运行步骤

### 推荐方式：

1. **双击运行** `run_with_mirror.bat`
2. 等待依赖下载（首次可能需要 5-10 分钟）
3. 应用会自动启动

### 手动方式：

```bash
cd e:\bin\cursor_project\image_study
flutter clean
flutter pub get
flutter run -d emulator-5556
```

## 其他镜像源（备选）

如果阿里云镜像仍然很慢，可以尝试：

### 清华大学镜像
```
PUB_HOSTED_URL=https://mirrors.tuna.tsinghua.edu.cn/dart-pub
FLUTTER_STORAGE_BASE_URL=https://mirrors.tuna.tsinghua.edu.cn/flutter
```

### 上海交大镜像
```
PUB_HOSTED_URL=https://dart-pub.mirrors.sjtug.sjtu.edu.cn
FLUTTER_STORAGE_BASE_URL=https://mirrors.sjtug.sjtu.edu.cn/flutter
```

## 常见问题

### Q: 下载很慢怎么办？
A: 首次下载 Gradle 和依赖需要时间，请耐心等待。可以尝试更换镜像源。

### Q: 仍然超时怎么办？
A: 
1. 检查网络连接
2. 尝试使用 VPN
3. 更换其他镜像源
4. 增加超时时间：在 `gradle.properties` 中添加
   ```
   systemProp.http.connectionTimeout=60000
   systemProp.http.socketTimeout=60000
   ```

### Q: 如何查看下载进度？
A: 使用详细模式运行：
```bash
flutter run -d emulator-5556 -v
```

## 验证配置

运行以下命令检查配置：
```bash
flutter doctor -v
```

## 预计时间

- **首次构建**: 5-15 分钟（需要下载 Gradle 和所有依赖）
- **后续构建**: 1-3 分钟

## 成功标志

当看到以下信息时表示成功：
```
✓ Built build\app\outputs\flutter-apk\app-debug.apk
Installing build\app\outputs\flutter-apk\app.apk...
```

祝运行成功！🚀

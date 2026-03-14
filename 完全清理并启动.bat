@echo off
chcp 65001 >nul
echo ========================================
echo   清理 Gradle 缓存并重新构建
echo ========================================
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/5] 清理 Flutter 缓存...
cd /d "e:\bin\cursor_project\image_study"
flutter clean

echo.
echo [2/5] 清理 Gradle 缓存...
cd android
if exist .gradle rmdir /s /q .gradle
if exist build rmdir /s /q build
if exist app\build rmdir /s /q app\build
if exist app\.cxx rmdir /s /q app\.cxx
cd ..

echo.
echo [3/5] 清理 Gradle 用户缓存...
if exist "%USERPROFILE%\.gradle\caches" (
    echo 清理 Gradle 全局缓存...
    rmdir /s /q "%USERPROFILE%\.gradle\caches"
)

echo.
echo [4/5] 获取 Flutter 依赖...
flutter pub get

echo.
echo [5/5] 启动应用...
echo.
echo 提示：首次运行需要下载 Gradle 和依赖，可能需要 10-20 分钟
echo       请耐心等待，不要关闭窗口...
echo.

flutter run -d emulator-5556

pause

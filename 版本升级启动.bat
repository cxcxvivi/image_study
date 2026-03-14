@echo off
chcp 65001 >nul
cls
echo ========================================
echo   版本升级后启动
echo ========================================
echo.
echo 已升级：
echo - Android Gradle Plugin: 8.7.2 → 8.9.1
echo - Kotlin: 2.0.21 → 2.1.0
echo - compileSdk: 34 → 35
echo - targetSdk: 34 → 35
echo - core-ktx: 1.12.0 → 1.15.0
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

cd /d "e:\bin\cursor_project\image_study"

echo [1/3] 清理缓存...
flutter clean >nul 2>&1
cd android
if exist .gradle (rmdir /s /q .gradle >nul 2>&1)
if exist build (rmdir /s /q build >nul 2>&1)
if exist app\build (rmdir /s /q app\build >nul 2>&1)
cd ..

echo [2/3] 获取依赖...
flutter pub get

echo.
echo [3/3] 启动应用...
echo.
echo 首次运行需要 10-20 分钟
echo 正在下载新版本的 Gradle 和依赖...
echo.

flutter run -d emulator-5556

echo.
if errorlevel 1 (
    echo ========================================
    echo   构建失败
    echo ========================================
) else (
    echo ========================================
    echo   成功！应用已启动
    echo ========================================
)
echo.
pause

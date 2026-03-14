@echo off
chcp 65001 >nul
cls
echo ========================================
echo   终极版 - 使用正确的 Kotlin 语法
echo ========================================
echo.
echo 关键修复：
echo 1. 使用正确的 Kotlin 语法读取 Flutter SDK 路径
echo 2. 使用 includeBuild 加载 Flutter 插件
echo 3. 直接指定 minSdk = 21
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

cd /d "e:\bin\cursor_project\image_study"

echo [1/3] 清理所有缓存...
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
echo ========================================
echo   首次运行需要 10-20 分钟
echo   正在下载 Gradle 和依赖...
echo   请耐心等待，不要关闭窗口
echo ========================================
echo.

flutter run -d emulator-5556

echo.
if errorlevel 1 (
    echo ========================================
    echo   构建失败
    echo ========================================
    echo.
    echo 如果还有问题，请提供完整错误信息
) else (
    echo ========================================
    echo   成功！应用已启动
    echo ========================================
)
echo.
pause

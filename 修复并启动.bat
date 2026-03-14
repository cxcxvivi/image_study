@echo off
chcp 65001 >nul
echo ========================================
echo   PictureStudy 修复并启动
echo ========================================
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/4] 清理旧的构建文件...
cd /d "e:\bin\cursor_project\image_study"
flutter clean

echo.
echo [2/4] 获取依赖包...
flutter pub get

echo.
echo [3/4] 清理 Gradle 缓存...
cd android
if exist .gradle rmdir /s /q .gradle
if exist build rmdir /s /q build
if exist app\build rmdir /s /q app\build
cd ..

echo.
echo [4/4] 启动应用...
echo.
echo 提示：首次运行需要下载 Gradle，可能需要 5-10 分钟
echo       请耐心等待...
echo.

flutter run -d emulator-5556

pause

@echo off
chcp 65001 >nul
echo ========================================
echo   PictureStudy 快速启动（国内镜像）
echo ========================================
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/3] 清理旧的构建文件...
cd /d "e:\bin\cursor_project\image_study"
flutter clean >nul 2>&1

echo [2/3] 获取依赖包...
flutter pub get

echo [3/3] 启动应用...
echo.
echo 提示：首次运行需要下载 Gradle，可能需要 5-10 分钟
echo       请耐心等待...
echo.

flutter run -d emulator-5556

pause

@echo off
chcp 65001 >nul
cls
echo ========================================
echo   完全清理并重新构建
echo ========================================
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

cd /d "e:\bin\cursor_project\image_study"

echo [1/5] 清理 Flutter 缓存...
flutter clean >nul 2>&1

echo [2/5] 清理 Gradle 缓存...
cd android
if exist .gradle (
    echo    - 删除 .gradle
    rmdir /s /q .gradle >nul 2>&1
)
if exist build (
    echo    - 删除 build
    rmdir /s /q build >nul 2>&1
)
if exist app\build (
    echo    - 删除 app\build
    rmdir /s /q app\build >nul 2>&1
)
cd ..

echo [3/5] 清理项目 build 文件夹...
if exist build (
    rmdir /s /q build >nul 2>&1
)

echo [4/5] 获取依赖...
flutter pub get

echo.
echo [5/5] 启动应用（compileSdk 已升级到 36）...
echo.
echo 首次运行需要 10-20 分钟
echo 正在下载依赖...
echo.

flutter run -d emulator-5556

echo.
if errorlevel 1 (
    echo ========================================
    echo   构建失败
    echo ========================================
) else (
    echo ========================================
    echo   成功！
    echo ========================================
)
echo.
pause

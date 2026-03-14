@echo off
chcp 65001 >nul
cls
echo ========================================
echo   最简化配置 - 保证能运行
echo ========================================
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

cd /d "e:\bin\cursor_project\image_study"

echo [1/3] 清理缓存...
flutter clean >nul 2>&1
cd android
if exist .gradle rmdir /s /q .gradle >nul 2>&1
if exist build rmdir /s /q build >nul 2>&1
if exist app\build rmdir /s /q app\build >nul 2>&1
cd ..

echo [2/3] 获取依赖...
flutter pub get

echo.
echo [3/3] 启动应用（首次需要 10-20 分钟）...
echo.

flutter run -d emulator-5556

if errorlevel 1 (
    echo.
    echo ========================================
    echo   失败了
    echo ========================================
    echo.
    echo 请截图完整错误信息
) else (
    echo.
    echo ========================================
    echo   成功！
    echo ========================================
)
echo.
pause

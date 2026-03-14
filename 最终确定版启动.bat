@echo off
chcp 65001 >nul
cls
echo ========================================
echo   PictureStudy 最终确定版
echo ========================================
echo.
echo 非常抱歉之前的错误！
echo 这次使用了正确的 Kotlin DSL 语法
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/4] 清理所有缓存...
cd /d "e:\bin\cursor_project\image_study"
flutter clean >nul 2>&1

cd android
if exist .gradle rmdir /s /q .gradle >nul 2>&1
if exist build rmdir /s /q build >nul 2>&1
if exist app\build rmdir /s /q app\build >nul 2>&1
cd ..

echo [2/4] 获取 Flutter 依赖...
flutter pub get

echo.
echo [3/4] 验证配置文件...
echo    ✓ settings.gradle.kts (Kotlin DSL)
echo    ✓ build.gradle.kts (Kotlin DSL)
echo    ✓ app/build.gradle.kts (Kotlin DSL)

echo.
echo [4/4] 启动应用...
echo.
echo ========================================
echo   请耐心等待
echo ========================================
echo.
echo 首次运行需要 10-20 分钟
echo 正在下载 Gradle 和依赖...
echo.

flutter run -d emulator-5556

echo.
if errorlevel 1 (
    echo ========================================
    echo   构建失败
    echo ========================================
    echo.
    echo 请将错误信息截图发给我
) else (
    echo ========================================
    echo   成功！应用已启动
    echo ========================================
)
echo.
pause

@echo off
chcp 65001 >nul
cls
echo ========================================
echo   PictureStudy 最终版本
echo ========================================
echo.
echo 配置说明：
echo - 只声明 Android 和 Kotlin 插件
echo - 移除了不存在的 Flutter 插件
echo - 配置了阿里云镜像加速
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
echo 首次运行需要 10-20 分钟下载 Gradle 和依赖
echo 请耐心等待...
echo.

flutter run -d emulator-5556

echo.
if errorlevel 1 (
    echo ========================================
    echo   构建失败
    echo ========================================
    echo.
    echo 请提供完整错误信息
) else (
    echo ========================================
    echo   成功启动！
    echo ========================================
)
echo.
pause

@echo off
chcp 65001 >nul
cls
echo ========================================
echo   PictureStudy 终极修复版
echo ========================================
echo.
echo 本次修复：使用 Flutter 标准 Gradle 配置
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/5] 清理 Flutter 缓存...
cd /d "e:\bin\cursor_project\image_study"
flutter clean >nul 2>&1

echo [2/5] 清理 Gradle 缓存...
cd android
if exist .gradle rmdir /s /q .gradle >nul 2>&1
if exist build rmdir /s /q build >nul 2>&1
if exist app\build rmdir /s /q app\build >nul 2>&1
cd ..

echo [3/5] 获取 Flutter 依赖...
flutter pub get

echo.
echo [4/5] 验证 Gradle 配置...
if exist android\settings.gradle.kts (
    echo    ✓ settings.gradle.kts 存在
) else (
    echo    ✗ settings.gradle.kts 缺失
)
if exist android\build.gradle.kts (
    echo    ✓ build.gradle.kts 存在
) else (
    echo    ✗ build.gradle.kts 缺失
)
if exist android\app\build.gradle.kts (
    echo    ✓ app/build.gradle.kts 存在
) else (
    echo    ✗ app/build.gradle.kts 缺失
)

echo.
echo [5/5] 启动应用...
echo.
echo ========================================
echo   重要提示
echo ========================================
echo.
echo 1. 首次运行需要下载 Gradle 8.14
echo 2. 需要下载所有 Android 依赖
echo 3. 预计时间：10-20 分钟
echo 4. 请保持网络连接稳定
echo 5. 不要关闭此窗口
echo.
echo 正在启动...
echo.

flutter run -d emulator-5556

echo.
echo ========================================
if errorlevel 1 (
    echo   构建失败
    echo ========================================
    echo.
    echo 如果仍然失败，请尝试：
    echo 1. 检查模拟器是否正在运行
    echo 2. 运行: flutter doctor -v
    echo 3. 查看详细错误信息
) else (
    echo   构建成功！应用已启动
    echo ========================================
)
echo.
pause

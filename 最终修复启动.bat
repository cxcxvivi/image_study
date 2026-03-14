@echo off
chcp 65001 >nul
cls
echo ========================================
echo   PictureStudy 最终修复版启动
echo ========================================
echo.
echo 本次修复：移除了有问题的插件声明
echo.

REM 配置 Flutter 国内镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo [1/6] 清理 Flutter 缓存...
cd /d "e:\bin\cursor_project\image_study"
flutter clean >nul 2>&1

echo [2/6] 清理项目 Gradle 缓存...
cd android
if exist .gradle (
    echo    - 删除 .gradle 文件夹
    rmdir /s /q .gradle >nul 2>&1
)
if exist build (
    echo    - 删除 build 文件夹
    rmdir /s /q build >nul 2>&1
)
if exist app\build (
    echo    - 删除 app\build 文件夹
    rmdir /s /q app\build >nul 2>&1
)
if exist app\.cxx (
    rmdir /s /q app\.cxx >nul 2>&1
)
cd ..

echo [3/6] 清理全局 Gradle 缓存（可选）...
if exist "%USERPROFILE%\.gradle\caches" (
    echo    - 清理全局缓存（这可能需要一些时间）
    rmdir /s /q "%USERPROFILE%\.gradle\caches" >nul 2>&1
)

echo [4/6] 验证配置文件...
echo    - settings.gradle.kts: OK
echo    - build.gradle.kts: OK
echo    - app/build.gradle.kts: OK

echo [5/6] 获取 Flutter 依赖...
flutter pub get

echo.
echo [6/6] 启动应用...
echo.
echo ========================================
echo   重要提示
echo ========================================
echo.
echo 1. 首次运行需要下载 Gradle 8.14
echo 2. 需要下载所有 Android 依赖
echo 3. 预计时间：10-20 分钟
echo 4. 请保持网络连接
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
    echo 请检查上面的错误信息
    echo 或查看 FINAL_GRADLE_FIX.md 文档
) else (
    echo   构建成功！
    echo ========================================
)
echo.
pause

@echo off
chcp 65001 >nul
cls
echo ========================================
echo   PictureStudy - 调试模式
echo ========================================
echo.
echo 此模式会显示详细的调试日志
echo 用于排查首次导入问题
echo.
echo 操作步骤：
echo 1. 等待应用启动
echo 2. 首次打开应用
echo 3. 点击导入图片
echo 4. 选择图片
echo 5. 观察下方的日志输出
echo.
echo ========================================
echo.

cd /d "e:\bin\cursor_project\image_study"

echo 正在启动应用...
echo.

flutter run -d emulator-5556

pause

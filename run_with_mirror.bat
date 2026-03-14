@echo off
echo 配置 Flutter 国内镜像...

REM 设置 Flutter 镜像
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

echo.
echo Flutter 镜像已配置：
echo PUB_HOSTED_URL=%PUB_HOSTED_URL%
echo FLUTTER_STORAGE_BASE_URL=%FLUTTER_STORAGE_BASE_URL%
echo.
echo 现在运行应用...
echo.

cd /d "e:\bin\cursor_project\image_study"
flutter clean
flutter pub get
flutter run -d emulator-5556

pause

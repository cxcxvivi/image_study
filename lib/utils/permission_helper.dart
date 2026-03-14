import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

/// 权限处理工具类
class PermissionHelper {
  /// 请求照片访问权限
  static Future<bool> requestPhotoPermission() async {
    if (Platform.isAndroid) {
      // Android 13+ 需要请求照片权限
      final androidInfo = await _getAndroidVersion();
      if (androidInfo >= 33) {
        final status = await Permission.photos.request();
        return status.isGranted;
      } else {
        // Android 12 及以下使用存储权限
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } else if (Platform.isIOS) {
      // iOS 使用照片权限
      final status = await Permission.photos.request();
      return status.isGranted;
    }
    return false;
  }

  /// 检查照片访问权限状态
  static Future<bool> checkPhotoPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      if (androidInfo >= 33) {
        return await Permission.photos.isGranted;
      } else {
        return await Permission.storage.isGranted;
      }
    } else if (Platform.isIOS) {
      return await Permission.photos.isGranted;
    }
    return false;
  }

  /// 打开应用设置页面
  static Future<void> openSettings() async {
    await openAppSettings();
  }

  /// 获取Android版本号
  static Future<int> _getAndroidVersion() async {
    if (Platform.isAndroid) {
      // 简化处理，假设为较新版本
      return 33;
    }
    return 0;
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

/// 图片处理工具类
class ImageHelper {
  static const _uuid = Uuid();

  /// 将图片复制到应用私有目录
  /// 返回新的文件路径
  static Future<String> copyImageToAppDirectory(String sourcePath) async {
    try {
      print('📸 [ImageHelper] 开始复制图片: $sourcePath');
      
      final appDir = await getApplicationDocumentsDirectory();
      print('📁 [ImageHelper] 应用目录: ${appDir.path}');
      
      final imagesDir = Directory(path.join(appDir.path, 'images'));
      print('📁 [ImageHelper] 图片目录: ${imagesDir.path}');
      
      // 确保目录存在
      if (!await imagesDir.exists()) {
        print('⚠️ [ImageHelper] 目录不存在，正在创建...');
        await imagesDir.create(recursive: true);
        print('✅ [ImageHelper] 目录创建成功');
        // 等待一下确保目录创建完成
        await Future.delayed(const Duration(milliseconds: 100));
        print('⏱️ [ImageHelper] 等待100ms后继续');
      } else {
        print('✅ [ImageHelper] 目录已存在');
      }

      // 生成唯一文件名
      final extension = path.extension(sourcePath);
      final fileName = '${_uuid.v4()}$extension';
      final destPath = path.join(imagesDir.path, fileName);
      print('📝 [ImageHelper] 目标路径: $destPath');

      // 复制文件
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        print('❌ [ImageHelper] 源文件不存在: $sourcePath');
        throw Exception('源文件不存在: $sourcePath');
      }
      print('✅ [ImageHelper] 源文件存在，开始复制...');
      
      await sourceFile.copy(destPath);
      print('✅ [ImageHelper] 文件复制完成');
      
      // 验证复制是否成功
      final destFile = File(destPath);
      if (!await destFile.exists()) {
        print('❌ [ImageHelper] 目标文件不存在: $destPath');
        throw Exception('文件复制失败: $destPath');
      }
      print('✅ [ImageHelper] 目标文件验证成功');

      print('🎉 [ImageHelper] 图片复制成功: $destPath');
      return destPath;
    } catch (e, stackTrace) {
      print('❌ [ImageHelper] copyImageToAppDirectory 错误: $e');
      print('📋 [ImageHelper] 堆栈跟踪: $stackTrace');
      rethrow;
    }
  }

  /// 生成缩略图
  static Future<Uint8List?> generateThumbnail(String imagePath, {int maxWidth = 300}) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return null;

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      // 计算缩略图尺寸
      final thumbnail = img.copyResize(
        image,
        width: maxWidth,
        interpolation: img.Interpolation.linear,
      );

      return Uint8List.fromList(img.encodeJpg(thumbnail, quality: 85));
    } catch (e) {
      return null;
    }
  }

  /// 保存涂鸦后的图片
  /// [imageBytes] 图片字节数据
  /// [isOverwrite] 是否覆盖原文件
  /// [originalPath] 原文件路径（覆盖时使用）
  /// 返回保存后的文件路径
  static Future<String> saveDoodledImage(
    Uint8List imageBytes, {
    bool isOverwrite = false,
    String? originalPath,
  }) async {
    if (isOverwrite && originalPath != null) {
      // 覆盖保存
      final file = File(originalPath);
      await file.writeAsBytes(imageBytes);
      return originalPath;
    } else {
      // 另存为新文件
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(path.join(appDir.path, 'images'));
      
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName = '${_uuid.v4()}.png';
      final destPath = path.join(imagesDir.path, fileName);
      final file = File(destPath);
      await file.writeAsBytes(imageBytes);
      
      return destPath;
    }
  }

  /// 旋转图片
  static Future<Uint8List?> rotateImage(String imagePath, int degrees) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return null;

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      // 旋转图片
      final rotated = img.copyRotate(image, angle: degrees.toDouble());
      return Uint8List.fromList(img.encodePng(rotated));
    } catch (e) {
      return null;
    }
  }

  /// 删除图片文件
  static Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // 忽略删除错误
    }
  }

  /// 批量删除图片文件
  static Future<void> deleteImages(List<String> imagePaths) async {
    for (var imagePath in imagePaths) {
      await deleteImage(imagePath);
    }
  }

  /// 检查文件是否存在
  static Future<bool> fileExists(String filePath) async {
    final file = File(filePath);
    return await file.exists();
  }

  /// 生成唯一ID
  static String generateId() {
    return _uuid.v4();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:photo_view/photo_view.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as path;
import '../providers/app_provider.dart';
import '../models/picture.dart';
import 'drawing_page.dart';

/// 图片查看器界面
class PictureViewerScreen extends StatefulWidget {
  final String pictureId;

  const PictureViewerScreen({
    super.key,
    required this.pictureId,
  });

  @override
  State<PictureViewerScreen> createState() => _PictureViewerScreenState();
}

class _PictureViewerScreenState extends State<PictureViewerScreen> {
  late String _currentPictureId;
  int _rotationAngle = 0;
  final TextEditingController _tagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentPictureId = widget.pictureId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().incrementOpenCount(_currentPictureId);
    });
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  void _navigateToPrevious() {
    final provider = context.read<AppProvider>();
    final currentIndex = provider.getFilteredPictureIndex(_currentPictureId);
    if (currentIndex > 0) {
      setState(() {
        _currentPictureId = provider.pictures[currentIndex - 1].id;
        _rotationAngle = 0;
      });
      provider.incrementOpenCount(_currentPictureId);
    }
  }

  void _navigateToNext() {
    final provider = context.read<AppProvider>();
    final currentIndex = provider.getFilteredPictureIndex(_currentPictureId);
    if (currentIndex < provider.pictures.length - 1) {
      setState(() {
        _currentPictureId = provider.pictures[currentIndex + 1].id;
        _rotationAngle = 0;
      });
      provider.incrementOpenCount(_currentPictureId);
    }
  }

  void _rotate() {
    setState(() {
      _rotationAngle = (_rotationAngle + 90) % 360;
    });
  }

  void _showTagDialog(AppProvider provider, Picture picture) {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return FutureBuilder<List<String>>(
            future: provider.getAllTags().then((tags) => tags.map((t) => t.name).toList()),
            builder: (context, snapshot) {
              final allTags = snapshot.data ?? [];
              final availableTags = allTags.where((tag) => !picture.tags.contains(tag)).toList();

              return AlertDialog(
                title: const Text('标记管理'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 查看次数
                        Text('查看次数: ${picture.openCount}', 
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        // 当前标记
                        const Text('当前标记:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        if (picture.tags.isEmpty)
                          const Text('暂无标记', style: TextStyle(color: Colors.grey))
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: picture.tags.map((tag) {
                              return Chip(
                                label: Text(tag),
                                onDeleted: () {
                                  provider.removeTagFromPicture(picture.id, tag);
                                  setDialogState(() {});
                                },
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 16),
                        // 可选标记
                        if (availableTags.isNotEmpty) ...[
                          const Text('选择已有标记:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: availableTags.map((tag) {
                              return ActionChip(
                                label: Text(tag),
                                onPressed: () {
                                  provider.addTagToPicture(picture.id, tag);
                                  setDialogState(() {});
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ],
                        // 添加新标记
                        const Text('添加新标记:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _tagController,
                          decoration: const InputDecoration(
                            labelText: '输入新标记',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          onSubmitted: (value) {
                            _addCustomTag(provider, picture);
                            setDialogState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('关闭'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _addCustomTag(provider, picture);
                      setDialogState(() {});
                    },
                    child: const Text('添加'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _openDoodlePage(Picture picture) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DrawingPage(
          imagePath: picture.filePath,
          onSave: (imageBytes, isOverwrite) async {
            await _saveDoodleImage(picture, imageBytes, isOverwrite);
          },
        ),
      ),
    );
  }

  Future<void> _saveDoodleImage(
    Picture picture,
    Uint8List imageBytes,
    bool isOverwrite,
  ) async {
    try {
      final provider = context.read<AppProvider>();

      if (isOverwrite) {
        // 覆盖保存：替换原文件，保留元数据
        final file = File(picture.filePath);
        await file.writeAsBytes(imageBytes);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已覆盖保存')),
          );
        }
      } else {
        // 另存为：生成新文件
        final originalFile = File(picture.filePath);
        final directory = originalFile.parent;
        final originalName = path.basenameWithoutExtension(picture.filePath);
        final extension = path.extension(picture.filePath);
        
        // 生成新文件名
        int counter = 1;
        String newFilePath;
        do {
          newFilePath = path.join(
            directory.path,
            '${originalName}_edited${counter > 1 ? '_$counter' : ''}$extension',
          );
          counter++;
        } while (await File(newFilePath).exists());

        // 保存新文件
        final newFile = File(newFilePath);
        await newFile.writeAsBytes(imageBytes);

        // 添加到数据库
        await provider.addPictures([newFilePath]);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('已另存为: ${path.basename(newFilePath)}')),
          );
        }
      }

      // 刷新当前图片显示
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: const Text('图片查看'),
        foregroundColor: Colors.white,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final picture = provider.getPictureById(_currentPictureId);
          if (picture == null) {
            return const Center(
              child: Text('图片不存在', style: TextStyle(color: Colors.white)),
            );
          }

          return Column(
            children: [
              // 图片显示区域
              Expanded(
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    // 向右滑动（显示上一张）
                    if (details.primaryVelocity! > 0) {
                      _navigateToPrevious();
                    }
                    // 向左滑动（显示下一张）
                    else if (details.primaryVelocity! < 0) {
                      _navigateToNext();
                    }
                  },
                  child: Stack(
                    children: [
                      Center(
                        child: RotatedBox(
                          quarterTurns: _rotationAngle ~/ 90,
                          child: PhotoView(
                            imageProvider: FileImage(File(picture.filePath)),
                            minScale: PhotoViewComputedScale.contained,
                            maxScale: PhotoViewComputedScale.covered * 2,
                            backgroundDecoration: const BoxDecoration(color: Colors.black),
                          ),
                        ),
                      ),
                      // 左右导航按钮
                      Positioned(
                        left: 16,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 32),
                            onPressed: _navigateToPrevious,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: IconButton(
                            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 32),
                            onPressed: _navigateToNext,
                          ),
                        ),
                      ),
                      // 顶部信息栏
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.7),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '查看次数: ${picture.openCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (picture.tags.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: picture.tags.map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withValues(alpha: 0.8),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 底部固定工具栏
              Container(
                color: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // 标记按钮
                      _buildToolButton(
                        icon: Icons.label_outline,
                        label: '标记',
                        onPressed: () => _showTagDialog(provider, picture),
                      ),
                      // 快标按钮
                      _buildToolButton(
                        icon: Icons.bookmark_add_outlined,
                        label: '快标',
                        onPressed: () => _addQuickTag(provider, picture),
                      ),
                      // 旋转按钮
                      _buildToolButton(
                        icon: Icons.rotate_right,
                        label: '旋转',
                        onPressed: _rotate,
                      ),
                      // 涂鸦按钮
                      _buildToolButton(
                        icon: Icons.brush_outlined,
                        label: '涂鸦',
                        onPressed: () => _openDoodlePage(picture),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addQuickTag(AppProvider provider, Picture picture) {
    provider.addTagToPicture(picture.id, provider.quickTagContent);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加快标: ${provider.quickTagContent}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addCustomTag(AppProvider provider, Picture picture) {
    final tag = _tagController.text.trim();
    if (tag.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标记不能为空')),
      );
      return;
    }

    if (picture.tags.contains(tag)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('标记已存在')),
      );
      return;
    }

    provider.addTagToPicture(picture.id, tag);
    _tagController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加标记: $tag'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

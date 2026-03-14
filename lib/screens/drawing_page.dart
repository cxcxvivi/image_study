import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// 绘制路径数据
class DrawingPath {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  DrawingPath({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

/// 涂鸦页面
class DrawingPage extends StatefulWidget {
  final String imagePath;
  final Function(Uint8List imageBytes, bool isOverwrite) onSave;

  const DrawingPage({
    super.key,
    required this.imagePath,
    required this.onSave,
  });

  @override
  State<DrawingPage> createState() => _DrawingPageState();
}

class _DrawingPageState extends State<DrawingPage> {
  final List<DrawingPath> _paths = [];
  final List<Offset> _currentPath = [];
  Color _selectedColor = Colors.red;
  double _strokeWidth = 3.0;
  ui.Image? _backgroundImage;
  bool _isLoading = true;
  
  // 缩放和平移相关
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  Offset _lastFocalPoint = Offset.zero;

  @override
  void initState() {
    super.initState();
    _loadBackgroundImage();
  }

  /// 加载背景图片
  Future<void> _loadBackgroundImage() async {
    try {
      final file = File(widget.imagePath);
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      setState(() {
        _backgroundImage = frame.image;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载图片失败: $e')),
        );
      }
    }
  }

  /// 撤销上一步
  void _undo() {
    if (_paths.isNotEmpty) {
      setState(() {
        _paths.removeLast();
      });
    }
  }

  /// 重置所有涂鸦
  void _reset() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('确认重置'),
        content: const Text('确定要清除所有涂鸦吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() {
                _paths.clear();
              });
            },
            child: const Text('确定', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// 完成并保存
  void _complete() async {
    if (_paths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('还没有涂鸦内容')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('保存涂鸦'),
        content: const Text('请选择保存方式：'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _saveImage(isOverwrite: false);
            },
            child: const Text('另存为'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _saveImage(isOverwrite: true);
            },
            child: const Text('覆盖保存', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  /// 保存图片
  Future<void> _saveImage({required bool isOverwrite}) async {
    if (_backgroundImage == null) return;

    try {
      // 显示加载对话框
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );
      }

      // 合成图片
      final imageBytes = await _compositeImage();

      // 关闭加载对话框
      if (mounted) {
        Navigator.pop(context);
      }

      // 调用保存回调
      widget.onSave(imageBytes, isOverwrite);

      // 返回上一页
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      // 关闭加载对话框
      if (mounted) {
        Navigator.pop(context);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    }
  }

  /// 合成图片（原图 + 涂鸦）
  Future<Uint8List> _compositeImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // 绘制背景图片
    if (_backgroundImage != null) {
      canvas.drawImage(_backgroundImage!, Offset.zero, Paint());
    }

    // 绘制所有涂鸦路径
    for (final path in _paths) {
      final paint = Paint()
        ..color = path.color
        ..strokeWidth = path.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < path.points.length - 1; i++) {
        canvas.drawLine(path.points[i], path.points[i + 1], paint);
      }
    }

    // 转换为图片
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      _backgroundImage?.width ?? 800,
      _backgroundImage?.height ?? 600,
    );

    // 转换为字节数据
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// 显示颜色选择器
  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('选择颜色'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            Colors.red,
            Colors.blue,
            Colors.green,
            Colors.black,
            Colors.white,
            Colors.yellow,
            Colors.orange,
            Colors.purple,
            Colors.pink,
            Colors.brown,
          ].map((color) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = color;
                });
                Navigator.pop(dialogContext);
              },
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(
                    color: _selectedColor == color ? Colors.blue : Colors.grey,
                    width: _selectedColor == color ? 3 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: const Text('涂鸦编辑'),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _paths.isEmpty ? null : _undo,
            tooltip: '撤销',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _paths.isEmpty ? null : _reset,
            tooltip: '重置',
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _complete,
            tooltip: '完成',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 画布区域
                Expanded(
                  child: GestureDetector(
                    onScaleStart: (details) {
                      _lastFocalPoint = details.focalPoint;
                    },
                    onScaleUpdate: (details) {
                      setState(() {
                        // 如果是单指，进行绘制
                        if (details.pointerCount == 1) {
                          // 将屏幕坐标转换为画布坐标
                          final localPosition = (details.localFocalPoint - _offset) / _scale;
                          if (_currentPath.isEmpty) {
                            _currentPath.add(localPosition);
                          } else {
                            _currentPath.add(localPosition);
                          }
                        } else {
                          // 多指操作：缩放和平移
                          _scale = (_scale * details.scale).clamp(0.5, 5.0);
                          _offset += details.focalPoint - _lastFocalPoint;
                          _lastFocalPoint = details.focalPoint;
                        }
                      });
                    },
                    onScaleEnd: (details) {
                      if (_currentPath.isNotEmpty && details.pointerCount == 0) {
                        setState(() {
                          _paths.add(DrawingPath(
                            points: List.from(_currentPath),
                            color: _selectedColor,
                            strokeWidth: _strokeWidth,
                          ));
                          _currentPath.clear();
                        });
                      }
                    },
                    child: Container(
                      color: Colors.grey[900],
                      child: CustomPaint(
                        painter: DrawingPainter(
                          backgroundImage: _backgroundImage,
                          paths: _paths,
                          currentPath: _currentPath,
                          currentColor: _selectedColor,
                          currentStrokeWidth: _strokeWidth,
                          scale: _scale,
                          offset: _offset,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
                // 底部工具栏
                Container(
                  color: Colors.black87,
                  padding: const EdgeInsets.all(16),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 颜色和笔刷大小
                        Row(
                          children: [
                            // 颜色选择
                            GestureDetector(
                              onTap: _showColorPicker,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _selectedColor,
                                  border: Border.all(color: Colors.white, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // 笔刷大小
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '笔刷大小: ${_strokeWidth.toInt()}px',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  Slider(
                                    value: _strokeWidth,
                                    min: 1,
                                    max: 10,
                                    divisions: 9,
                                    onChanged: (value) {
                                      setState(() {
                                        _strokeWidth = value;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// 绘制画笔
class DrawingPainter extends CustomPainter {
  final ui.Image? backgroundImage;
  final List<DrawingPath> paths;
  final List<Offset> currentPath;
  final Color currentColor;
  final double currentStrokeWidth;
  final double scale;
  final Offset offset;

  DrawingPainter({
    required this.backgroundImage,
    required this.paths,
    required this.currentPath,
    required this.currentColor,
    required this.currentStrokeWidth,
    required this.scale,
    required this.offset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 应用变换
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    // 绘制背景图片（居中显示，适应屏幕）
    if (backgroundImage != null) {
      final imageWidth = backgroundImage!.width.toDouble();
      final imageHeight = backgroundImage!.height.toDouble();
      final canvasWidth = size.width;
      final canvasHeight = size.height;

      // 计算缩放比例以适应屏幕
      final scaleX = canvasWidth / imageWidth;
      final scaleY = canvasHeight / imageHeight;
      final fitScale = scaleX < scaleY ? scaleX : scaleY;

      // 计算居中位置
      final scaledWidth = imageWidth * fitScale;
      final scaledHeight = imageHeight * fitScale;
      final dx = (canvasWidth - scaledWidth) / 2 / scale;
      final dy = (canvasHeight - scaledHeight) / 2 / scale;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.scale(fitScale);
      canvas.drawImage(backgroundImage!, Offset.zero, Paint());
      canvas.restore();
    }

    // 绘制已完成的路径
    for (final path in paths) {
      final paint = Paint()
        ..color = path.color
        ..strokeWidth = path.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < path.points.length - 1; i++) {
        canvas.drawLine(path.points[i], path.points[i + 1], paint);
      }
    }

    // 绘制当前路径
    if (currentPath.length > 1) {
      final paint = Paint()
        ..color = currentColor
        ..strokeWidth = currentStrokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < currentPath.length - 1; i++) {
        canvas.drawLine(currentPath[i], currentPath[i + 1], paint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

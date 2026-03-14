import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// 涂鸦画板组件
class DoodlePainter extends StatefulWidget {
  final String imagePath;
  final Function(ui.Image) onImageReady;

  const DoodlePainter({
    super.key,
    required this.imagePath,
    required this.onImageReady,
  });

  @override
  State<DoodlePainter> createState() => _DoodlePainterState();
}

class _DoodlePainterState extends State<DoodlePainter> {
  final List<DrawingPoint> _points = [];
  Color _selectedColor = Colors.red;
  double _strokeWidth = 3.0;
  bool _isEraser = false;
  ui.Image? _backgroundImage;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  /// 加载背景图片
  Future<void> _loadImage() async {
    final image = await _loadImageFromPath(widget.imagePath);
    setState(() {
      _backgroundImage = image;
    });
  }

  /// 从路径加载图片
  Future<ui.Image> _loadImageFromPath(String path) async {
    final data = await DefaultAssetBundle.of(context).load(path);
    final bytes = data.buffer.asUint8List();
    return await decodeImageFromList(bytes);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 工具栏
        _buildToolbar(),
        // 画布
        Expanded(
          child: Container(
            color: Colors.grey[200],
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  _points.add(
                    DrawingPoint(
                      offset: details.localPosition,
                      paint: Paint()
                        ..color = _isEraser ? Colors.white : _selectedColor
                        ..strokeWidth = _strokeWidth
                        ..strokeCap = StrokeCap.round
                        ..blendMode = _isEraser ? BlendMode.clear : BlendMode.srcOver,
                    ),
                  );
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _points.add(
                    DrawingPoint(
                      offset: details.localPosition,
                      paint: Paint()
                        ..color = _isEraser ? Colors.white : _selectedColor
                        ..strokeWidth = _strokeWidth
                        ..strokeCap = StrokeCap.round
                        ..blendMode = _isEraser ? BlendMode.clear : BlendMode.srcOver,
                    ),
                  );
                });
              },
              onPanEnd: (details) {
                setState(() {
                  _points.add(DrawingPoint(offset: null, paint: Paint()));
                });
              },
              child: CustomPaint(
                painter: _DrawingPainter(
                  points: _points,
                  backgroundImage: _backgroundImage,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建工具栏
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.white,
      child: Row(
        children: [
          // 颜色选择
          IconButton(
            icon: Icon(Icons.palette, color: _selectedColor),
            onPressed: _showColorPicker,
          ),
          const SizedBox(width: 8),
          // 画笔粗细
          Text('粗细: ${_strokeWidth.toInt()}'),
          Slider(
            value: _strokeWidth,
            min: 1,
            max: 20,
            onChanged: (value) {
              setState(() {
                _strokeWidth = value;
              });
            },
          ),
          // 橡皮擦
          IconButton(
            icon: Icon(
              Icons.cleaning_services,
              color: _isEraser ? Colors.blue : Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _isEraser = !_isEraser;
              });
            },
          ),
          // 重置
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _points.clear();
              });
            },
          ),
        ],
      ),
    );
  }

  /// 显示颜色选择器
  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择颜色'),
        content: SingleChildScrollView(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Colors.red,
              Colors.blue,
              Colors.green,
              Colors.yellow,
              Colors.orange,
              Colors.purple,
              Colors.black,
              Colors.white,
            ].map((color) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedColor = color;
                    _isEraser = false;
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// 获取涂鸦后的图片
  Future<ui.Image> getImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // 绘制背景图片
    if (_backgroundImage != null) {
      canvas.drawImage(_backgroundImage!, Offset.zero, Paint());
    }
    
    // 绘制涂鸦
    for (int i = 0; i < _points.length - 1; i++) {
      if (_points[i].offset != null && _points[i + 1].offset != null) {
        canvas.drawLine(
          _points[i].offset!,
          _points[i + 1].offset!,
          _points[i].paint,
        );
      }
    }
    
    final picture = recorder.endRecording();
    return await picture.toImage(
      _backgroundImage?.width ?? 800,
      _backgroundImage?.height ?? 600,
    );
  }
}

/// 绘制点数据
class DrawingPoint {
  final Offset? offset;
  final Paint paint;

  DrawingPoint({
    required this.offset,
    required this.paint,
  });
}

/// 自定义画笔
class _DrawingPainter extends CustomPainter {
  final List<DrawingPoint> points;
  final ui.Image? backgroundImage;

  _DrawingPainter({
    required this.points,
    this.backgroundImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制背景图片
    if (backgroundImage != null) {
      canvas.drawImage(backgroundImage!, Offset.zero, Paint());
    }
    
    // 绘制涂鸦
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i].offset != null && points[i + 1].offset != null) {
        canvas.drawLine(
          points[i].offset!,
          points[i + 1].offset!,
          points[i].paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/app_provider.dart';
import '../models/filter_config.dart';
import '../utils/permission_helper.dart';
import '../widgets/picture_grid_item.dart';
import 'picture_viewer_screen.dart';
import 'tag_management_screen.dart';

/// 图片库主界面
class PictureLibraryScreen extends StatefulWidget {
  const PictureLibraryScreen({super.key});

  @override
  State<PictureLibraryScreen> createState() => _PictureLibraryScreenState();
}

class _PictureLibraryScreenState extends State<PictureLibraryScreen> {
  final ImagePicker _picker = ImagePicker();
  
  // 筛选对话框临时状态
  CountFilterType? _tempCountFilterType;
  int? _tempCountFilterValue;
  List<String> _tempTagFilters = [];
  bool _tempShowUntaggedOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initialize();
    });
  }

  /// 导入图片
  Future<void> _importImages() async {
    print('🎬 [PictureLibrary] 开始导入图片流程');
    try {
      print('🔐 [PictureLibrary] 检查照片权限');
      final hasPermission = await PermissionHelper.checkPhotoPermission();
      print('🔐 [PictureLibrary] 权限状态: $hasPermission');
      
      if (!hasPermission) {
        print('⚠️ [PictureLibrary] 没有权限，请求权限');
        final granted = await PermissionHelper.requestPhotoPermission();
        print('🔐 [PictureLibrary] 权限授予结果: $granted');
        
        if (!granted) {
          print('❌ [PictureLibrary] 权限被拒绝');
          if (mounted) {
            _showPermissionDeniedDialog();
          }
          return;
        }
        // 权限刚授予，等待更长时间
        // 特别是"部分图片授权"需要更多时间处理
        print('⏱️ [PictureLibrary] 权限刚授予，等待1000ms（支持部分图片授权）');
        await Future.delayed(const Duration(milliseconds: 1000));
      }

      print('📱 [PictureLibrary] 打开图片选择器');
      final List<XFile> images = await _picker.pickMultiImage();
      print('📸 [PictureLibrary] 选择了 ${images.length} 张图片');
      
      if (images.isEmpty) {
        print('⚠️ [PictureLibrary] 没有选择图片');
        return;
      }

      // 验证图片路径
      final imagePaths = images.map((img) => img.path).toList();
      print('📋 [PictureLibrary] 图片路径列表: $imagePaths');
      
      // 检查路径是否有效
      bool hasValidPath = false;
      for (var path in imagePaths) {
        if (path.isNotEmpty) {
          hasValidPath = true;
          print('✅ [PictureLibrary] 有效路径: $path');
        } else {
          print('⚠️ [PictureLibrary] 空路径');
        }
      }
      
      if (!hasValidPath) {
        print('❌ [PictureLibrary] 没有有效的图片路径');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('获取图片路径失败，请重试')),
          );
        }
        return;
      }

      print('🔍 [PictureLibrary] 检查 mounted 状态: $mounted');
      if (!mounted) {
        print('⚠️ [PictureLibrary] Widget 已销毁，取消导入');
        return;
      }

      print('⏳ [PictureLibrary] 显示加载对话框');
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      
      print('🚀 [PictureLibrary] 调用 addPictures');
      await context.read<AppProvider>().addPictures(imagePaths);
      print('✅ [PictureLibrary] addPictures 完成');

      if (mounted) {
        print('✅ [PictureLibrary] 关闭加载对话框');
        Navigator.pop(context);
        print('✅ [PictureLibrary] 显示成功提示');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功导入 ${images.length} 张图片')),
        );
      }
      print('🎉 [PictureLibrary] 导入流程完成');
    } catch (e, stackTrace) {
      print('❌ [PictureLibrary] 导入失败: $e');
      print('📋 [PictureLibrary] 堆栈跟踪: $stackTrace');
      
      // 关闭加载对话框（如果存在）
      if (mounted && Navigator.canPop(context)) {
        print('🔙 [PictureLibrary] 关闭加载对话框');
        Navigator.pop(context);
      }
      
      if (mounted) {
        print('⚠️ [PictureLibrary] 显示错误提示');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导入失败: $e')),
        );
      }
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('需要权限'),
        content: const Text('需要访问照片权限才能导入图片。请在设置中授予权限。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PermissionHelper.openSettings();
            },
            child: const Text('去设置'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Consumer<AppProvider>(
            builder: (context, provider, child) {
              if (provider.isEditMode) {
                return _buildEditModeToolbar(provider);
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(child: _buildPictureGrid()),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('图片学习'),
      actions: [
        Consumer<AppProvider>(
          builder: (context, provider, child) {
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showFilterDialog(provider),
                ),
                if (provider.hasFilter)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.label),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TagManagementScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPictureGrid() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.pictures.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.photo_library, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('还没有图片', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text('点击右下角 + 按钮导入图片', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
              ],
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.75,
          ),
          itemCount: provider.pictures.length,
          itemBuilder: (context, index) {
            final picture = provider.pictures[index];
            return PictureGridItem(
              pictureId: picture.id,
              imagePath: picture.filePath,
              openCount: picture.openCount,
              tags: picture.tags,
              isSelected: provider.selectedPictureIds.contains(picture.id),
              isEditMode: provider.isEditMode,
              onTap: () {
                if (provider.isEditMode) {
                  provider.togglePictureSelection(picture.id);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PictureViewerScreen(pictureId: picture.id),
                    ),
                  );
                }
              },
              onLongPress: () {
                if (!provider.isEditMode) {
                  provider.toggleEditMode();
                  provider.togglePictureSelection(picture.id);
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildFAB() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isEditMode) return const SizedBox.shrink();
        return FloatingActionButton(
          onPressed: _importImages,
          child: const Icon(Icons.add),
        );
      },
    );
  }

  /// 显示筛选对话框
  void _showFilterDialog(AppProvider provider) {
    // 初始化临时状态
    _tempCountFilterType = provider.filterConfig.countFilter?.type;
    _tempCountFilterValue = provider.filterConfig.countFilter?.value;
    _tempTagFilters = List.from(provider.filterConfig.tagFilters);
    _tempShowUntaggedOnly = provider.filterConfig.showUntaggedOnly;

    final countController = TextEditingController(
      text: _tempCountFilterValue?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                const Text('筛选条件'),
                const Spacer(),
                if (provider.hasFilter)
                  TextButton(
                    onPressed: () {
                      setDialogState(() {
                        _tempCountFilterType = null;
                        _tempCountFilterValue = null;
                        _tempTagFilters.clear();
                        _tempShowUntaggedOnly = false;
                        countController.clear();
                      });
                      // 立即应用清除
                      provider.clearFilters();
                    },
                    child: const Text('清除', style: TextStyle(fontSize: 14)),
                  ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 查看次数筛选
                    const Text(
                      '查看次数',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        // 比较符号选择
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButton<CountFilterType>(
                            value: _tempCountFilterType,
                            hint: const Text('选择'),
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(
                                value: CountFilterType.greaterOrEqual,
                                child: Text('≥  大于等于', style: TextStyle(fontSize: 16)),
                              ),
                              DropdownMenuItem(
                                value: CountFilterType.lessOrEqual,
                                child: Text('≤  小于等于', style: TextStyle(fontSize: 16)),
                              ),
                              DropdownMenuItem(
                                value: CountFilterType.equal,
                                child: Text('=  等于', style: TextStyle(fontSize: 16)),
                              ),
                            ],
                            onChanged: (type) {
                              setDialogState(() {
                                _tempCountFilterType = type;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 次数输入
                        Expanded(
                          child: TextField(
                            controller: countController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '次数',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (value) {
                              _tempCountFilterValue = int.tryParse(value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // 标记筛选
                    const Text(
                      '标记筛选',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    // 无标签选项
                    CheckboxListTile(
                      title: const Text('只显示无标签图片'),
                      value: _tempShowUntaggedOnly,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (value) {
                        setDialogState(() {
                          _tempShowUntaggedOnly = value ?? false;
                          if (_tempShowUntaggedOnly) {
                            // 选择无标签时，清除其他标记筛选
                            _tempTagFilters.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<String>>(
                      future: provider.getAllTags().then((tags) => tags.map((t) => t.name).toList()),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Text('暂无标记', style: TextStyle(color: Colors.grey));
                        }

                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: snapshot.data!.map((tag) {
                            final isSelected = _tempTagFilters.contains(tag);
                            return FilterChip(
                              label: Text(tag),
                              selected: isSelected,
                              onSelected: _tempShowUntaggedOnly ? null : (selected) {
                                setDialogState(() {
                                  if (selected) {
                                    _tempTagFilters.add(tag);
                                  } else {
                                    _tempTagFilters.remove(tag);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('取消'),
              ),
              ElevatedButton(
                onPressed: () {
                  // 应用筛选
                  CountFilter? countFilter;
                  if (_tempCountFilterType != null && _tempCountFilterValue != null) {
                    countFilter = CountFilter(
                      type: _tempCountFilterType!,
                      value: _tempCountFilterValue!,
                    );
                  }

                  provider.setFilter(
                    provider.filterConfig.copyWith(
                      countFilter: countFilter,
                      tagFilters: _tempTagFilters,
                      showUntaggedOnly: _tempShowUntaggedOnly,
                    ),
                  );

                  Navigator.pop(dialogContext);
                },
                child: const Text('确定'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEditModeToolbar(AppProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border(bottom: BorderSide(color: Colors.blue[200]!)),
      ),
      child: Row(
        children: [
          Text('已选择 ${provider.selectedPictureIds.length} 项', style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          TextButton(
            onPressed: () => provider.toggleSelectAll(),
            child: Text(provider.selectedPictureIds.length == provider.pictures.length ? '取消全选' : '全选'),
          ),
          TextButton(
            onPressed: () => _deleteSelected(provider),
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => provider.toggleEditMode(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  void _deleteSelected(AppProvider provider) {
    if (provider.selectedPictureIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择要删除的图片')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除选中的 ${provider.selectedPictureIds.length} 张图片吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              
              navigator.pop();
              await provider.deleteSelectedPictures();
              if (mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('删除成功')),
                );
              }
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

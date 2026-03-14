import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/tag_info.dart';

/// 标记管理界面
class TagManagementScreen extends StatefulWidget {
  const TagManagementScreen({super.key});

  @override
  State<TagManagementScreen> createState() => _TagManagementScreenState();
}

class _TagManagementScreenState extends State<TagManagementScreen> {
  final TextEditingController _quickTagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    _quickTagController.text = provider.quickTagContent;
  }

  @override
  void dispose() {
    _quickTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('标记管理'),
      ),
      body: Column(
        children: [
          // 快标设置
          _buildQuickTagSetting(),
          const Divider(),
          // 标记列表
          Expanded(
            child: _buildTagList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickTagSetting() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '快速标记设置',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '设置快标按钮的默认标记内容',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quickTagController,
                  decoration: const InputDecoration(
                    labelText: '快标内容',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final content = _quickTagController.text.trim();
                  if (content.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('快标内容不能为空')),
                    );
                    return;
                  }
                  context.read<AppProvider>().setQuickTagContent(content);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('快标设置已保存')),
                  );
                },
                child: const Text('保存'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTagList() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return FutureBuilder<List<TagInfo>>(
          future: provider.getAllTags(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  '暂无标记',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            final tags = snapshot.data!;
            return ListView.builder(
              itemCount: tags.length,
              itemBuilder: (context, index) {
                final tag = tags[index];
                return ListTile(
                  title: Text(tag.name),
                  subtitle: Text('使用次数: ${tag.count}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showRenameDialog(provider, tag.name),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteDialog(provider, tag.name),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showRenameDialog(AppProvider provider, String oldTag) {
    final controller = TextEditingController(text: oldTag);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重命名标记'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '新标记名称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              final newTag = controller.text.trim();
              if (newTag.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('标记名称不能为空')),
                );
                return;
              }
              if (newTag == oldTag) {
                Navigator.pop(context);
                return;
              }
              Navigator.pop(context);
              await provider.renameTag(oldTag, newTag);
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('标记已重命名')),
                );
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(AppProvider provider, String tag) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除标记'),
        content: Text('确定要删除标记 "$tag" 吗？\n此操作将从所有图片中移除该标记。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.deleteTag(tag);
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('标记已删除')),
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

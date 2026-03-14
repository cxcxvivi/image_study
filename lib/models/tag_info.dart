/// 标记信息模型（用于标记管理界面）
class TagInfo {
  final String name; // 标记名称
  final int count; // 使用次数

  TagInfo({
    required this.name,
    required this.count,
  });

  TagInfo copyWith({
    String? name,
    int? count,
  }) {
    return TagInfo(
      name: name ?? this.name,
      count: count ?? this.count,
    );
  }
}

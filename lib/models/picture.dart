/// 图片数据模型
class Picture {
  final String id; // 唯一标识符
  final String filePath; // 应用私有目录中的文件路径
  final int openCount; // 打开次数
  final List<String> tags; // 标记列表
  final DateTime createdAt; // 创建时间
  final DateTime lastModified; // 最后修改时间

  Picture({
    required this.id,
    required this.filePath,
    this.openCount = 0,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? lastModified,
  })  : tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now(),
        lastModified = lastModified ?? DateTime.now();

  /// 从数据库Map创建Picture对象
  factory Picture.fromMap(Map<String, dynamic> map) {
    return Picture(
      id: map['id'] as String,
      filePath: map['filePath'] as String,
      openCount: map['openCount'] as int,
      tags: (map['tags'] as String).split(',').where((t) => t.isNotEmpty).toList(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastModified: DateTime.parse(map['lastModified'] as String),
    );
  }

  /// 转换为数据库Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'filePath': filePath,
      'openCount': openCount,
      'tags': tags.join(','),
      'createdAt': createdAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
    };
  }

  /// 复制并修改部分字段
  Picture copyWith({
    String? id,
    String? filePath,
    int? openCount,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? lastModified,
  }) {
    return Picture(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      openCount: openCount ?? this.openCount,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      lastModified: lastModified ?? this.lastModified,
    );
  }

  /// 增加打开次数
  Picture incrementOpenCount() {
    return copyWith(
      openCount: openCount + 1,
      lastModified: DateTime.now(),
    );
  }

  /// 添加标记（去重）
  Picture addTag(String tag) {
    if (tags.contains(tag)) {
      return this;
    }
    return copyWith(
      tags: [...tags, tag],
      lastModified: DateTime.now(),
    );
  }

  /// 移除标记
  Picture removeTag(String tag) {
    return copyWith(
      tags: tags.where((t) => t != tag).toList(),
      lastModified: DateTime.now(),
    );
  }

  /// 更新标记（用于标记重命名）
  Picture updateTag(String oldTag, String newTag) {
    return copyWith(
      tags: tags.map((t) => t == oldTag ? newTag : t).toList(),
      lastModified: DateTime.now(),
    );
  }
}

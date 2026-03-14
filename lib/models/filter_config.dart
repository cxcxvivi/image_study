/// 筛选配置模型
class FilterConfig {
  final CountFilter? countFilter; // 次数筛选
  final List<String> tagFilters; // 标记筛选（或关系）
  final bool showUntaggedOnly; // 只显示无标签图片

  FilterConfig({
    this.countFilter,
    List<String>? tagFilters,
    this.showUntaggedOnly = false,
  }) : tagFilters = tagFilters ?? [];

  bool get hasFilter => countFilter != null || tagFilters.isNotEmpty || showUntaggedOnly;

  FilterConfig copyWith({
    CountFilter? countFilter,
    List<String>? tagFilters,
    bool? showUntaggedOnly,
    bool clearCountFilter = false,
  }) {
    return FilterConfig(
      countFilter: clearCountFilter ? null : (countFilter ?? this.countFilter),
      tagFilters: tagFilters ?? this.tagFilters,
      showUntaggedOnly: showUntaggedOnly ?? this.showUntaggedOnly,
    );
  }

  FilterConfig clearFilters() {
    return FilterConfig();
  }
}

/// 次数筛选条件
class CountFilter {
  final CountFilterType type; // 筛选类型
  final int value; // 筛选值

  CountFilter({
    required this.type,
    required this.value,
  });

  bool matches(int count) {
    switch (type) {
      case CountFilterType.equal:
        return count == value;
      case CountFilterType.greaterOrEqual:
        return count >= value;
      case CountFilterType.lessOrEqual:
        return count <= value;
    }
  }
}

enum CountFilterType {
  equal, // 等于
  greaterOrEqual, // 大于等于
  lessOrEqual, // 小于等于
}

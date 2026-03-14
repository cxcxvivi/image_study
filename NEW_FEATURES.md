# 三个新功能实现说明

## ✅ 功能1：标记时提供已存在的标签供选择

### 功能描述
在标记管理对话框中，显示所有已存在的标签，用户可以直接点击选择添加，无需手动输入。

### 实现方式

#### 1. 使用 FutureBuilder 加载所有标签
```dart
FutureBuilder<List<String>>(
  future: provider.getAllTags().then((tags) => tags.map((t) => t.name).toList()),
  builder: (context, snapshot) {
    final allTags = snapshot.data ?? [];
    final availableTags = allTags.where((tag) => !picture.tags.contains(tag)).toList();
    // ...
  },
)
```

#### 2. 显示可选标签
```dart
if (availableTags.isNotEmpty) ...[
  const Text('选择已有标记:', style: TextStyle(fontWeight: FontWeight.bold)),
  Wrap(
    children: availableTags.map((tag) {
      return ActionChip(
        label: Text(tag),
        onPressed: () {
          provider.addTagToPicture(picture.id, tag);
          setDialogState(() {}); // 刷新对话框
        },
      );
    }).toList(),
  ),
]
```

#### 3. 使用 StatefulBuilder 实现对话框内刷新
```dart
showDialog(
  context: context,
  builder: (dialogContext) => StatefulBuilder(
    builder: (context, setDialogState) {
      // 对话框内容
      // 使用 setDialogState 刷新界面
    },
  ),
);
```

### 用户体验
- ✅ 显示所有已存在的标签（排除已添加的）
- ✅ 点击标签芯片即可添加
- ✅ 添加后立即刷新显示
- ✅ 仍可手动输入新标签

---

## ✅ 功能2：图片查看页支持左右滑动切换

### 功能描述
在图片查看页面，向右滑动显示上一张图片，向左滑动显示下一张图片。

### 实现方式

使用 `GestureDetector` 的 `onHorizontalDragEnd` 检测滑动方向：

```dart
GestureDetector(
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
      // PhotoView 和其他内容
    ],
  ),
)
```

### 滑动逻辑
- `primaryVelocity > 0`：向右滑动 → 上一张
- `primaryVelocity < 0`：向左滑动 → 下一张

### 用户体验
- ✅ 自然的滑动手势
- ✅ 与移动端常见操作一致
- ✅ 保留原有的箭头按钮
- ✅ 支持图片缩放（PhotoView）

---

## ✅ 功能3：筛选条件添加"无标签"选项

### 功能描述
在筛选对话框中添加"只显示无标签图片"选项，方便用户筛选未打标签的图片。

### 实现方式

#### 1. 扩展 FilterConfig 模型
```dart
class FilterConfig {
  final CountFilter? countFilter;
  final List<String> tagFilters;
  final bool showUntaggedOnly; // 新增：只显示无标签

  FilterConfig({
    this.countFilter,
    List<String>? tagFilters,
    this.showUntaggedOnly = false,
  }) : tagFilters = tagFilters ?? [];

  bool get hasFilter => 
    countFilter != null || 
    tagFilters.isNotEmpty || 
    showUntaggedOnly; // 包含无标签筛选
}
```

#### 2. 更新筛选逻辑
```dart
void _applyFilters() {
  _filteredPictures = _allPictures.where((picture) {
    // 次数筛选
    if (_filterConfig.countFilter != null) {
      if (!_filterConfig.countFilter!.matches(picture.openCount)) {
        return false;
      }
    }
    
    // 无标签筛选
    if (_filterConfig.showUntaggedOnly) {
      if (picture.tags.isNotEmpty) {
        return false;
      }
    }
    
    // 标记筛选（或关系）
    if (_filterConfig.tagFilters.isNotEmpty) {
      // ...
    }
    
    return true;
  }).toList();
}
```

#### 3. 添加 UI 控件
```dart
CheckboxListTile(
  title: const Text('只显示无标签图片'),
  value: _tempShowUntaggedOnly,
  onChanged: (value) {
    setDialogState(() {
      _tempShowUntaggedOnly = value ?? false;
      if (_tempShowUntaggedOnly) {
        // 选择无标签时，清除其他标记筛选
        _tempTagFilters.clear();
      }
    });
  },
)
```

#### 4. 互斥逻辑
- 选择"无标签"时，自动清除其他标记筛选
- 选择"无标签"时，禁用其他标记芯片

```dart
FilterChip(
  label: Text(tag),
  selected: isSelected,
  onSelected: _tempShowUntaggedOnly ? null : (selected) {
    // 只有未选择"无标签"时才能选择其他标记
  },
)
```

### 用户体验
- ✅ 一键筛选无标签图片
- ✅ 与其他标记筛选互斥
- ✅ 清晰的视觉反馈
- ✅ 方便批量打标签

---

## 修改的文件

1. ✅ `lib/screens/picture_viewer_screen.dart`
   - 标记对话框：显示可选标签
   - 图片查看：支持左右滑动

2. ✅ `lib/screens/picture_library_screen.dart`
   - 筛选对话框：添加"无标签"选项

3. ✅ `lib/models/filter_config.dart`
   - 添加 `showUntaggedOnly` 字段

4. ✅ `lib/providers/app_provider.dart`
   - 更新筛选逻辑支持"无标签"

---

## 使用示例

### 标记功能
1. 打开图片查看页
2. 点击底部"标记"按钮
3. 在"选择已有标记"区域点击标签芯片
4. 标签立即添加到图片

### 滑动切换
1. 打开图片查看页
2. 向右滑动 → 上一张图片
3. 向左滑动 → 下一张图片

### 无标签筛选
1. 点击筛选按钮
2. 勾选"只显示无标签图片"
3. 点击"确定"
4. 只显示没有任何标签的图片

---

所有功能已实现完成！🎉

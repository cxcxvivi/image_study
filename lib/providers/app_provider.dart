import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/picture.dart';
import '../models/filter_config.dart';
import '../models/tag_info.dart';
import '../database/database_helper.dart';
import '../utils/image_helper.dart';

/// 应用状态管理 Provider
class AppProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  // 图片列表
  List<Picture> _allPictures = [];
  List<Picture> _filteredPictures = [];
  
  // 筛选配置
  FilterConfig _filterConfig = FilterConfig();
  
  // 快标内容
  String _quickTagContent = '重点';
  
  // 编辑模式
  bool _isEditMode = false;
  Set<String> _selectedPictureIds = {};
  
  // 加载状态
  bool _isLoading = false;

  // Getters
  List<Picture> get pictures => _filteredPictures;
  FilterConfig get filterConfig => _filterConfig;
  String get quickTagContent => _quickTagContent;
  bool get isEditMode => _isEditMode;
  Set<String> get selectedPictureIds => _selectedPictureIds;
  bool get isLoading => _isLoading;
  bool get hasFilter => _filterConfig.hasFilter;

  /// 初始化数据
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    await _loadQuickTagContent();
    await loadPictures();
    
    _isLoading = false;
    notifyListeners();
  }

  /// 加载所有图片
  Future<void> loadPictures() async {
    _allPictures = await _dbHelper.getAllPictures();
    _applyFilters();
    notifyListeners();
  }

  /// 添加图片
  Future<void> addPictures(List<String> imagePaths) async {
    print('🚀 [AppProvider] 开始添加图片，数量: ${imagePaths.length}');
    try {
      final newPictures = <Picture>[];
      
      for (var i = 0; i < imagePaths.length; i++) {
        final imagePath = imagePaths[i];
        print('📸 [AppProvider] 处理第 ${i + 1}/${imagePaths.length} 张图片');
        try {
          // 复制图片到应用目录
          final newPath = await ImageHelper.copyImageToAppDirectory(imagePath);
          
          // 创建图片记录
          final picture = Picture(
            id: ImageHelper.generateId(),
            filePath: newPath,
          );
          
          newPictures.add(picture);
          print('✅ [AppProvider] 第 ${i + 1} 张图片处理成功');
        } catch (e, stackTrace) {
          print('❌ [AppProvider] 复制图片失败: $imagePath');
          print('❌ [AppProvider] 错误: $e');
          print('📋 [AppProvider] 堆栈跟踪: $stackTrace');
          // 继续处理其他图片
        }
      }
      
      if (newPictures.isEmpty) {
        print('❌ [AppProvider] 没有成功复制任何图片');
        throw Exception('没有成功复制任何图片');
      }
      
      print('💾 [AppProvider] 准备插入数据库，数量: ${newPictures.length}');
      // 批量插入数据库
      await _dbHelper.insertPictures(newPictures);
      print('✅ [AppProvider] 数据库插入成功');
      
      print('🔄 [AppProvider] 重新加载图片列表');
      await loadPictures();
      print('🎉 [AppProvider] 添加图片完成，成功: ${newPictures.length}/${imagePaths.length}');
    } catch (e, stackTrace) {
      print('❌ [AppProvider] 添加图片失败: $e');
      print('📋 [AppProvider] 堆栈跟踪: $stackTrace');
      rethrow;
    }
  }

  /// 更新图片
  Future<void> updatePicture(Picture picture) async {
    await _dbHelper.updatePicture(picture);
    await loadPictures();
  }

  /// 删除选中的图片
  Future<void> deleteSelectedPictures() async {
    if (_selectedPictureIds.isEmpty) return;
    
    // 获取要删除的图片
    final picturesToDelete = _allPictures
        .where((p) => _selectedPictureIds.contains(p.id))
        .toList();
    
    // 删除文件
    final filePaths = picturesToDelete.map((p) => p.filePath).toList();
    await ImageHelper.deleteImages(filePaths);
    
    // 删除数据库记录
    await _dbHelper.deletePictures(_selectedPictureIds.toList());
    
    // 清空选择
    _selectedPictureIds.clear();
    _isEditMode = false;
    
    await loadPictures();
  }

  /// 删除单张图片
  Future<void> deletePicture(String pictureId) async {
    final picture = _allPictures.firstWhere((p) => p.id == pictureId);
    
    // 删除文件
    await ImageHelper.deleteImage(picture.filePath);
    
    // 删除数据库记录
    await _dbHelper.deletePicture(pictureId);
    
    await loadPictures();
  }

  /// 增加图片打开次数
  Future<void> incrementOpenCount(String pictureId) async {
    final picture = _allPictures.firstWhere((p) => p.id == pictureId);
    final updatedPicture = picture.incrementOpenCount();
    await updatePicture(updatedPicture);
  }

  /// 为图片添加标记
  Future<void> addTagToPicture(String pictureId, String tag) async {
    final picture = _allPictures.firstWhere((p) => p.id == pictureId);
    final updatedPicture = picture.addTag(tag);
    await updatePicture(updatedPicture);
  }

  /// 从图片移除标记
  Future<void> removeTagFromPicture(String pictureId, String tag) async {
    final picture = _allPictures.firstWhere((p) => p.id == pictureId);
    final updatedPicture = picture.removeTag(tag);
    await updatePicture(updatedPicture);
  }

  /// 获取所有标记
  Future<List<TagInfo>> getAllTags() async {
    return await _dbHelper.getAllTags();
  }

  /// 重命名标记
  Future<void> renameTag(String oldTag, String newTag) async {
    await _dbHelper.renameTag(oldTag, newTag);
    await loadPictures();
  }

  /// 删除标记
  Future<void> deleteTag(String tag) async {
    await _dbHelper.deleteTag(tag);
    await loadPictures();
  }

  /// 设置筛选条件
  void setFilter(FilterConfig config) {
    _filterConfig = config;
    _applyFilters();
    notifyListeners();
  }

  /// 清除筛选
  void clearFilters() {
    _filterConfig = FilterConfig();
    _applyFilters();
    notifyListeners();
  }

  /// 应用筛选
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
        bool hasAnyTag = false;
        for (var tag in _filterConfig.tagFilters) {
          if (picture.tags.contains(tag)) {
            hasAnyTag = true;
            break;
          }
        }
        if (!hasAnyTag) return false;
      }
      
      return true;
    }).toList();
  }

  /// 切换编辑模式
  void toggleEditMode() {
    _isEditMode = !_isEditMode;
    if (!_isEditMode) {
      _selectedPictureIds.clear();
    }
    notifyListeners();
  }

  /// 切换图片选择状态
  void togglePictureSelection(String pictureId) {
    if (_selectedPictureIds.contains(pictureId)) {
      _selectedPictureIds.remove(pictureId);
    } else {
      _selectedPictureIds.add(pictureId);
    }
    notifyListeners();
  }

  /// 全选/取消全选
  void toggleSelectAll() {
    if (_selectedPictureIds.length == _filteredPictures.length) {
      _selectedPictureIds.clear();
    } else {
      _selectedPictureIds = _filteredPictures.map((p) => p.id).toSet();
    }
    notifyListeners();
  }

  /// 保存快标内容
  Future<void> setQuickTagContent(String content) async {
    _quickTagContent = content;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quick_tag_content', content);
    notifyListeners();
  }

  /// 加载快标内容
  Future<void> _loadQuickTagContent() async {
    final prefs = await SharedPreferences.getInstance();
    _quickTagContent = prefs.getString('quick_tag_content') ?? '重点';
  }

  /// 根据ID获取图片
  Picture? getPictureById(String id) {
    try {
      return _allPictures.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 获取当前筛选结果中图片的索引
  int getFilteredPictureIndex(String pictureId) {
    return _filteredPictures.indexWhere((p) => p.id == pictureId);
  }

  /// 保存涂鸦图片（覆盖）
  Future<void> saveDoodledImageOverwrite(String pictureId, String newPath) async {
    final picture = _allPictures.firstWhere((p) => p.id == pictureId);
    final updatedPicture = picture.copyWith(
      filePath: newPath,
      lastModified: DateTime.now(),
    );
    await updatePicture(updatedPicture);
  }

  /// 保存涂鸦图片（另存为）
  Future<void> saveDoodledImageAsNew(String newPath) async {
    final picture = Picture(
      id: ImageHelper.generateId(),
      filePath: newPath,
    );
    await _dbHelper.insertPicture(picture);
    await loadPictures();
  }
}

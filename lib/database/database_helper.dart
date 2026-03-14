import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/picture.dart';
import '../models/tag_info.dart';

/// 数据库操作类
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// 获取数据库实例
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('picture_study.db');
    return _database!;
  }

  /// 初始化数据库
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// 创建数据库表
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pictures (
        id TEXT PRIMARY KEY,
        filePath TEXT NOT NULL,
        openCount INTEGER NOT NULL DEFAULT 0,
        tags TEXT NOT NULL DEFAULT '',
        createdAt TEXT NOT NULL,
        lastModified TEXT NOT NULL
      )
    ''');

    // 创建索引以提高查询性能
    await db.execute('CREATE INDEX idx_openCount ON pictures(openCount)');
    await db.execute('CREATE INDEX idx_createdAt ON pictures(createdAt)');
  }

  /// 插入图片记录
  Future<void> insertPicture(Picture picture) async {
    final db = await database;
    await db.insert(
      'pictures',
      picture.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 批量插入图片记录
  Future<void> insertPictures(List<Picture> pictures) async {
    final db = await database;
    final batch = db.batch();
    for (var picture in pictures) {
      batch.insert(
        'pictures',
        picture.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// 更新图片记录
  Future<void> updatePicture(Picture picture) async {
    final db = await database;
    await db.update(
      'pictures',
      picture.toMap(),
      where: 'id = ?',
      whereArgs: [picture.id],
    );
  }

  /// 删除图片记录
  Future<void> deletePicture(String id) async {
    final db = await database;
    await db.delete(
      'pictures',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 批量删除图片记录
  Future<void> deletePictures(List<String> ids) async {
    final db = await database;
    final batch = db.batch();
    for (var id in ids) {
      batch.delete(
        'pictures',
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }

  /// 获取所有图片记录
  Future<List<Picture>> getAllPictures() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pictures',
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Picture.fromMap(map)).toList();
  }

  /// 根据ID获取图片记录
  Future<Picture?> getPictureById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pictures',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Picture.fromMap(maps.first);
  }

  /// 检查图片是否存在（基于文件路径）
  Future<bool> pictureExists(String filePath) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pictures',
      where: 'filePath = ?',
      whereArgs: [filePath],
    );
    return maps.isNotEmpty;
  }

  /// 获取所有标记及其使用次数
  Future<List<TagInfo>> getAllTags() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pictures');
    
    // 统计标记使用次数
    final Map<String, int> tagCounts = {};
    for (var map in maps) {
      final tags = (map['tags'] as String).split(',').where((t) => t.isNotEmpty);
      for (var tag in tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    // 转换为TagInfo列表并按使用次数降序排序
    final tagInfos = tagCounts.entries
        .map((e) => TagInfo(name: e.key, count: e.value))
        .toList();
    tagInfos.sort((a, b) => b.count.compareTo(a.count));
    
    return tagInfos;
  }

  /// 重命名标记（更新所有使用该标记的图片）
  Future<void> renameTag(String oldTag, String newTag) async {
    final db = await database;
    final pictures = await getAllPictures();
    
    final batch = db.batch();
    for (var picture in pictures) {
      if (picture.tags.contains(oldTag)) {
        final updatedPicture = picture.updateTag(oldTag, newTag);
        batch.update(
          'pictures',
          updatedPicture.toMap(),
          where: 'id = ?',
          whereArgs: [picture.id],
        );
      }
    }
    await batch.commit(noResult: true);
  }

  /// 删除标记（从所有图片中移除该标记）
  Future<void> deleteTag(String tag) async {
    final db = await database;
    final pictures = await getAllPictures();
    
    final batch = db.batch();
    for (var picture in pictures) {
      if (picture.tags.contains(tag)) {
        final updatedPicture = picture.removeTag(tag);
        batch.update(
          'pictures',
          updatedPicture.toMap(),
          where: 'id = ?',
          whereArgs: [picture.id],
        );
      }
    }
    await batch.commit(noResult: true);
  }

  /// 关闭数据库
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

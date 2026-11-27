import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';
import '../models/category_model.dart';
import '../models/project_model.dart';

class StorageService {
  late Box _projectsBox;
  late Box _categoriesBox;
  late Box _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _projectsBox = await Hive.openBox(AppConstants.projectsBox);
    _categoriesBox = await Hive.openBox(AppConstants.categoriesBox);
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);
  }

  bool get isDefaultsInitialized =>
      _settingsBox.get(AppConstants.initializedKey, defaultValue: false) == true;

  Future<void> markDefaultsInitialized() async {
    await _settingsBox.put(AppConstants.initializedKey, true);
  }

  String getLanguageCode() {
    final saved = _settingsBox.get(AppConstants.langKey);
    if (saved == 'ar' || saved == 'en') return saved as String;
    return 'ar';
  }

  Future<void> setLanguageCode(String code) async {
    await _settingsBox.put(AppConstants.langKey, code);
  }

  // --- المشاريع ---
  List<ProjectModel> getAllProjects() {
    final items = <ProjectModel>[];
    for (final key in _projectsBox.keys) {
      final raw = _projectsBox.get(key);
      if (raw is Map) {
        items.add(ProjectModel.fromMap(Map<String, dynamic>.from(raw)));
      }
    }
    return items;
  }

  Future<void> saveProject(ProjectModel project) async {
    await _projectsBox.put(project.id, project.toMap());
  }

  Future<void> deleteProject(String id) async {
    await _projectsBox.delete(id);
  }

  Future<void> replaceAllProjects(List<ProjectModel> projects) async {
    await _projectsBox.clear();
    final mapData = <String, dynamic>{
      for (final p in projects) p.id: p.toMap(),
    };
    await _projectsBox.putAll(mapData);
  }

  // --- التصنيفات ---
  List<CategoryModel> getAllCategories() {
    final items = <CategoryModel>[];
    for (final key in _categoriesBox.keys) {
      final raw = _categoriesBox.get(key);
      if (raw is Map) {
        items.add(CategoryModel.fromMap(Map<String, dynamic>.from(raw)));
      }
    }
    return items;
  }

  Future<void> saveCategory(CategoryModel category) async {
    await _categoriesBox.put(category.id, category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _categoriesBox.delete(id);
  }

  Future<void> replaceAllCategories(List<CategoryModel> categories) async {
    await _categoriesBox.clear();
    final mapData = <String, dynamic>{
      for (final c in categories) c.id: c.toMap(),
    };
    await _categoriesBox.putAll(mapData);
  }
}

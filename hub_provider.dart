import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';
import '../models/category_model.dart';
import '../models/project_model.dart';
import '../services/backup_service.dart';
import '../services/media_service.dart';
import '../services/storage_service.dart';

enum ProjectSortOrder {
  updatedDesc,
  updatedAsc,
  titleAsc,
  favoritesFirst,
}

class HubProvider extends ChangeNotifier {
  final StorageService _storageService;
  final MediaService _mediaService = MediaService();
  final BackupService _backupService = BackupService();

  HubProvider(this._storageService);

  String _langCode = 'ar';
  List<ProjectModel> _projects = [];
  List<CategoryModel> _categories = [];

  String _searchQuery = '';
  String _selectedCategoryId = 'all';
  ProjectStatus? _selectedStatus;
  ProjectSortOrder _sortOrder = ProjectSortOrder.updatedDesc;
  bool _isLoading = true;

  String get langCode => _langCode;
  bool get isArabic => _langCode == 'ar';
  bool get isLoading => _isLoading;

  List<ProjectModel> get allProjects => List.unmodifiable(_projects);
  List<CategoryModel> get categories => List.unmodifiable(_categories);

  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;
  ProjectStatus? get selectedStatus => _selectedStatus;
  ProjectSortOrder get sortOrder => _sortOrder;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _langCode = _storageService.getLanguageCode();
    _categories = _storageService.getAllCategories();

    if (_categories.isEmpty && !_storageService.isDefaultsInitialized) {
      final defaults = AppConstants.defaultCategories
          .map(
            (item) => CategoryModel(
              id: item['id']!,
              nameEn: item['en']!,
              nameAr: item['ar']!,
            ),
          )
          .toList();
      await _storageService.replaceAllCategories(defaults);
      await _storageService.markDefaultsInitialized();
      _categories = defaults;
    }

    _projects = _storageService.getAllProjects();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (code != 'ar' && code != 'en') return;
    _langCode = code;
    await _storageService.setLanguageCode(code);
    notifyListeners();
  }

  // --- الإحصائيات ---
  int get totalCount => _projects.length;
  int get publishedCount =>
      _projects.where((p) => p.status == ProjectStatus.published).length;
  int get inProgressCount =>
      _projects.where((p) => p.status == ProjectStatus.inProgress).length;
  int get pausedCount =>
      _projects.where((p) => p.status == ProjectStatus.paused).length;
  int get archivedCount =>
      _projects.where((p) => p.status == ProjectStatus.archived).length;
  int get favoritesCount => _projects.where((p) => p.isFavorite).length;

  List<ProjectModel> get recentProjects {
    final sorted = [..._projects]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(5).toList();
  }

  List<ProjectModel> get needsCompletionProjects {
    final list = _projects.where((p) => p.needsCompletion).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<ProjectModel> get favoriteProjects {
    final list = _projects.where((p) => p.isFavorite).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  // --- البحث والفلترة والترتيب ---
  List<ProjectModel> get filteredProjects {
    final query = _searchQuery.trim().toLowerCase();

    final list = _projects.where((p) {
      final matchesCategory =
          _selectedCategoryId == 'all' || p.categoryId == _selectedCategoryId;
      final matchesStatus =
          _selectedStatus == null || p.status == _selectedStatus;
      final matchesQuery = query.isEmpty ||
          p.title.toLowerCase().contains(query) ||
          p.shortDescription.toLowerCase().contains(query) ||
          p.fullDetails.toLowerCase().contains(query);

      return matchesCategory && matchesStatus && matchesQuery;
    }).toList();

    switch (_sortOrder) {
      case ProjectSortOrder.updatedDesc:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case ProjectSortOrder.updatedAsc:
        list.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case ProjectSortOrder.titleAsc:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case ProjectSortOrder.favoritesFirst:
        list.sort((a, b) {
          if (a.isFavorite == b.isFavorite) {
            return b.updatedAt.compareTo(a.updatedAt);
          }
          return a.isFavorite ? -1 : 1;
        });
        break;
    }

    return list;
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategoryFilter(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setStatusFilter(ProjectStatus? status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSortOrder(ProjectSortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategoryId = 'all';
    _selectedStatus = null;
    _sortOrder = ProjectSortOrder.updatedDesc;
    notifyListeners();
  }

  CategoryModel? categoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return _categories.isNotEmpty ? _categories.first : null;
    }
  }

  // --- إدارة المشاريع ---
  Future<void> addOrUpdateProject(ProjectModel project) async {
    await _storageService.saveProject(project);
    final idx = _projects.indexWhere((p) => p.id == project.id);
    if (idx >= 0) {
      _projects[idx] = project;
    } else {
      _projects.add(project);
    }
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    await _storageService.deleteProject(id);
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final idx = _projects.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    final updated = _projects[idx].copyWith(
      isFavorite: !_projects[idx].isFavorite,
      updatedAt: DateTime.now(),
    );
    await _storageService.saveProject(updated);
    _projects[idx] = updated;
    notifyListeners();
  }

  // --- إدارة التصنيفات ---
  Future<void> addCategory({required String nameEn, required String nameAr}) async {
    final cleanEn = nameEn.trim();
    final cleanAr = nameAr.trim();
    if (cleanEn.isEmpty && cleanAr.isEmpty) return;

    final cat = CategoryModel(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      nameEn: cleanEn.isEmpty ? cleanAr : cleanEn,
      nameAr: cleanAr.isEmpty ? cleanEn : cleanAr,
    );
    await _storageService.saveCategory(cat);
    _categories.add(cat);
    notifyListeners();
  }

  Future<void> renameCategory(CategoryModel updated) async {
    await _storageService.saveCategory(updated);
    final idx = _categories.indexWhere((c) => c.id == updated.id);
    if (idx >= 0) {
      _categories[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    if (_categories.length <= 1) return;
    _categories.removeWhere((c) => c.id == id);
    await _storageService.deleteCategory(id);

    final fallbackId = _categories.first.id;
    for (int i = 0; i < _projects.length; i++) {
      if (_projects[i].categoryId == id) {
        final migrated = _projects[i].copyWith(categoryId: fallbackId);
        _projects[i] = migrated;
        await _storageService.saveProject(migrated);
      }
    }

    if (_selectedCategoryId == id) {
      _selectedCategoryId = 'all';
    }
    notifyListeners();
  }

  // --- الصور والنسخ الاحتياطي ---
  Future<String?> pickProjectImageBase64() {
    return _mediaService.pickAndEncodeImage();
  }

  Future<String?> exportBackupFile() {
    return _backupService.exportBackup(
      projects: _projects,
      categories: _categories,
    );
  }

  Future<int> importBackupFile() async {
    final bundle = await _backupService.importBackup();
    if (bundle == null) return -1;

    if (bundle.categories.isNotEmpty) {
      _categories = bundle.categories;
      await _storageService.replaceAllCategories(_categories);
    }

    _projects = bundle.projects;
    await _storageService.replaceAllProjects(_projects);
    notifyListeners();
    return _projects.length;
  }
}

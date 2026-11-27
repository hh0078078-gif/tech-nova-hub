import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/category_model.dart';
import '../models/project_model.dart';

class BackupBundle {
  final List<ProjectModel> projects;
  final List<CategoryModel> categories;
  final DateTime exportedAt;

  const BackupBundle({
    required this.projects,
    required this.categories,
    required this.exportedAt,
  });
}

class BackupService {
  Future<String?> exportBackup({
    required List<ProjectModel> projects,
    required List<CategoryModel> categories,
  }) async {
    final payload = jsonEncode({
      'app': 'TECH_NOVA_HUB',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories.map((e) => e.toMap()).toList(),
      'projects': projects.map((e) => e.toMap()).toList(),
    });

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = 'TechNovaHub_Backup_$timestamp.json';

    if (Platform.isWindows) {
      final savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Export TECH NOVA HUB Backup',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (savePath == null) return null;

      final finalPath = savePath.toLowerCase().endsWith('.json')
          ? savePath
          : '$savePath.json';
      await File(finalPath).writeAsString(payload, flush: true);
      return finalPath;
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(payload, flush: true);
      return file.path;
    }
  }

  Future<BackupBundle?> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.isEmpty) return null;
    final path = result.files.single.path;
    if (path == null) return null;

    final rawContent = await File(path).readAsString();
    final decoded = jsonDecode(rawContent);
    if (decoded is! Map) return null;

    final data = Map<String, dynamic>.from(decoded);
    if (data['app'] != 'TECH_NOVA_HUB') {
      throw const FormatException('Invalid TECH NOVA HUB backup file.');
    }

    final rawCategories = data['categories'];
    final categories = rawCategories is List
        ? rawCategories
            .whereType()
            .map((e) => CategoryModel.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : <CategoryModel>[];

    final rawProjects = data['projects'];
    final projects = rawProjects is List
        ? rawProjects
            .whereType()
            .map((e) => ProjectModel.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : <ProjectModel>[];

    final exportedAt =
        DateTime.tryParse(data['exportedAt']?.toString() ?? '') ?? DateTime.now();

    return BackupBundle(
      projects: projects,
      categories: categories,
      exportedAt: exportedAt,
    );
  }
}

import 'project_link_model.dart';

enum ProjectStatus {
  published,
  inProgress,
  paused,
  archived,
}

class ProjectModel {
  final String id;
  final String title;
  final String shortDescription;
  final String fullDetails;
  final String privateNotes;
  final String categoryId;
  final ProjectStatus status;
  final bool isFavorite;
  final String? imageBase64;
  final List<ProjectLinkModel> links;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.shortDescription,
    this.fullDetails = '',
    this.privateNotes = '',
    required this.categoryId,
    this.status = ProjectStatus.inProgress,
    this.isFavorite = false,
    this.imageBase64,
    this.links = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get needsCompletion {
    final missingDetails = fullDetails.trim().isEmpty;
    final missingLinks = links.isEmpty;
    return status == ProjectStatus.inProgress ||
        status == ProjectStatus.paused ||
        missingDetails ||
        missingLinks;
  }

  ProjectModel copyWith({
    String? id,
    String? title,
    String? shortDescription,
    String? fullDetails,
    String? privateNotes,
    String? categoryId,
    ProjectStatus? status,
    bool? isFavorite,
    String? imageBase64,
    bool clearImage = false,
    List<ProjectLinkModel>? links,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      shortDescription: shortDescription ?? this.shortDescription,
      fullDetails: fullDetails ?? this.fullDetails,
      privateNotes: privateNotes ?? this.privateNotes,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      imageBase64: clearImage ? null : (imageBase64 ?? this.imageBase64),
      links: links ?? this.links,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'shortDescription': shortDescription,
      'fullDetails': fullDetails,
      'privateNotes': privateNotes,
      'categoryId': categoryId,
      'status': status.name,
      'isFavorite': isFavorite,
      'imageBase64': imageBase64,
      'links': links.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    final rawStatus = map['status'];
    ProjectStatus parsedStatus = ProjectStatus.inProgress;
    if (rawStatus is int && rawStatus >= 0 && rawStatus < ProjectStatus.values.length) {
      parsedStatus = ProjectStatus.values[rawStatus];
    } else if (rawStatus is String) {
      parsedStatus = ProjectStatus.values.firstWhere(
        (e) => e.name == rawStatus,
        orElse: () => ProjectStatus.inProgress,
      );
    }

    final rawLinks = map['links'];
    final parsedLinks = rawLinks is List
        ? rawLinks
            .whereType()
            .map((e) => ProjectLinkModel.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : <ProjectLinkModel>[];

    return ProjectModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      shortDescription: map['shortDescription']?.toString() ?? '',
      fullDetails: map['fullDetails']?.toString() ?? '',
      privateNotes: map['privateNotes']?.toString() ?? '',
      categoryId: map['categoryId']?.toString() ?? '',
      status: parsedStatus,
      isFavorite: map['isFavorite'] == true,
      imageBase64: map['imageBase64']?.toString(),
      links: parsedLinks,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class ProjectLinkModel {
  final String id;
  final String title;
  final String url;
  final String type; // website, github, download, preview, social, custom

  const ProjectLinkModel({
    required this.id,
    required this.title,
    required this.url,
    this.type = 'custom',
  });

  ProjectLinkModel copyWith({
    String? id,
    String? title,
    String? url,
    String? type,
  }) {
    return ProjectLinkModel(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'type': type,
    };
  }

  factory ProjectLinkModel.fromMap(Map<String, dynamic> map) {
    return ProjectLinkModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      url: map['url']?.toString() ?? '',
      type: map['type']?.toString() ?? 'custom',
    );
  }
}

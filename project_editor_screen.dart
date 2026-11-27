import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_strings.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/section_header.dart';
import '../models/project_link_model.dart';
import '../models/project_model.dart';
import '../providers/hub_provider.dart';
import '../services/media_service.dart';

class ProjectEditorScreen extends StatefulWidget {
  final ProjectModel? existingProject;

  const ProjectEditorScreen({
    super.key,
    this.existingProject,
  });

  @override
  State<ProjectEditorScreen> createState() => _ProjectEditorScreenState();
}

class _ProjectEditorScreenState extends State<ProjectEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _shortDescCtrl;
  late final TextEditingController _fullDetailsCtrl;
  late final TextEditingController _notesCtrl;

  late String _selectedCategoryId;
  late ProjectStatus _selectedStatus;
  late bool _isFavorite;
  String? _imageBase64;
  late List<ProjectLinkModel> _links;
  bool _isSaving = false;

  static const List<String> _linkTypes = [
    'website',
    'github',
    'download',
    'preview',
    'social',
    'custom',
  ];

  @override
  void initState() {
    super.initState();
    final hub = context.read<HubProvider>();
    final existing = widget.existingProject;

    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _shortDescCtrl =
        TextEditingController(text: existing?.shortDescription ?? '');
    _fullDetailsCtrl = TextEditingController(text: existing?.fullDetails ?? '');
    _notesCtrl = TextEditingController(text: existing?.privateNotes ?? '');

    final fallbackCategory =
        hub.categories.isNotEmpty ? hub.categories.first.id : 'cat_websites';
    _selectedCategoryId = existing?.categoryId ?? fallbackCategory;
    _selectedStatus = existing?.status ?? ProjectStatus.inProgress;
    _isFavorite = existing?.isFavorite ?? false;
    _imageBase64 = existing?.imageBase64;
    _links = existing != null
        ? existing.links.map((e) => e.copyWith()).toList()
        : <ProjectLinkModel>[];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _shortDescCtrl.dispose();
    _fullDetailsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final hub = context.read<HubProvider>();
    final encoded = await hub.pickProjectImageBase64();
    if (encoded != null && mounted) {
      setState(() => _imageBase64 = encoded);
    }
  }

  Future<void> _showLinkDialog({ProjectLinkModel? initial, int? index}) async {
    final hub = context.read<HubProvider>();
    final strings = AppStrings(hub.langCode);

    final titleController = TextEditingController(text: initial?.title ?? '');
    final urlController = TextEditingController(text: initial?.url ?? '');
    String selectedType = initial?.type ?? 'website';

    final result = await showDialog<ProjectLinkModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.bgElevated,
          title: Text(
            strings.tr('add_link'),
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: strings.tr('link_title'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: strings.tr('link_url'),
                    hintText: 'https://...',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  dropdownColor: AppColors.bgElevated,
                  decoration: InputDecoration(
                    labelText: strings.tr('link_type'),
                  ),
                  items: _linkTypes
                      .map(
                        (type) => DropdownMenuItem(
                          value: type,
                          child: Text(
                            type.toUpperCase(),
                            style: const TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedType = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(strings.tr('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final url = urlController.text.trim();
                if (title.isEmpty || url.isEmpty) return;
                Navigator.pop(
                  ctx,
                  ProjectLinkModel(
                    id: initial?.id ??
                        'lnk_${DateTime.now().microsecondsSinceEpoch}',
                    title: title,
                    url: url,
                    type: selectedType,
                  ),
                );
              },
              child: Text(strings.tr('save')),
            ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (index != null && index >= 0 && index < _links.length) {
          _links[index] = result;
        } else {
          _links.add(result);
        }
      });
    }
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final hub = context.read<HubProvider>();
    final now = DateTime.now();
    final existing = widget.existingProject;

    final project = ProjectModel(
      id: existing?.id ?? 'prj_${now.millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      shortDescription: _shortDescCtrl.text.trim(),
      fullDetails: _fullDetailsCtrl.text.trim(),
      privateNotes: _notesCtrl.text.trim(),
      categoryId: _selectedCategoryId,
      status: _selectedStatus,
      isFavorite: _isFavorite,
      imageBase64: _imageBase64,
      links: _links,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await hub.addOrUpdateProject(project);

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
    }
  }

  String _statusLabel(AppStrings strings, ProjectStatus status) {
    switch (status) {
      case ProjectStatus.published:
        return strings.tr('published');
      case ProjectStatus.inProgress:
        return strings.tr('in_progress');
      case ProjectStatus.paused:
        return strings.tr('paused');
      case ProjectStatus.archived:
        return strings.tr('archived');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final strings = AppStrings(hub.langCode);
        final isEditing = widget.existingProject != null;
        final imageBytes = MediaService.decodeBase64(_imageBase64);

        final validCategoryIds = hub.categories.map((c) => c.id).toSet();
        if (!validCategoryIds.contains(_selectedCategoryId) &&
            hub.categories.isNotEmpty) {
          _selectedCategoryId = hub.categories.first.id;
        }

        return Scaffold(
          backgroundColor: AppColors.bgVoid,
          appBar: AppBar(
            title: Text(
              isEditing ? strings.tr('edit') : strings.tr('add_project'),
            ),
            actions: [
              TextButton.icon(
                onPressed: _isSaving ? null : _saveProject,
                icon: _isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.check_rounded,
                        color: AppColors.purpleBright,
                      ),
                label: Text(
                  strings.tr('save'),
                  style: const TextStyle(
                    color: AppColors.purpleBright,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.7, -0.7),
                radius: 1.25,
                colors: [
                  Color(0x248B5CF6),
                  AppColors.bgPrimary,
                  AppColors.bgVoid,
                ],
              ),
            ),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // صورة أو شعار المشروع
                  GlassCard(
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 82,
                            height: 82,
                            color: AppColors.bgVoid,
                            child: imageBytes != null
                                ? Image.memory(imageBytes, fit: BoxFit.cover)
                                : const Icon(
                                    Icons.image_rounded,
                                    size: 34,
                                    color: AppColors.purpleBright,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.tr('pick_image'),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hub.isArabic
                                    ? 'يتم ضغط الصورة وحفظها محلياً ضمن بيانات المشروع'
                                    : 'Compressed and embedded locally inside the project',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _pickImage,
                                    icon: const Icon(
                                      Icons.photo_library_rounded,
                                      size: 16,
                                    ),
                                    label: Text(strings.tr('pick_image')),
                                  ),
                                  if (_imageBase64 != null)
                                    TextButton(
                                      onPressed: () =>
                                          setState(() => _imageBase64 = null),
                                      child: Text(
                                        strings.tr('delete'),
                                        style: const TextStyle(
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // البيانات الأساسية
                  SectionHeader(
                    title: hub.isArabic ? 'البيانات الأساسية' : 'Basic Info',
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _titleCtrl,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: strings.tr('project_title'),
                          ),
                          validator: (val) =>
                              (val == null || val.trim().isEmpty)
                                  ? (hub.isArabic
                                      ? 'اسم المشروع مطلوب'
                                      : 'Project title is required')
                                  : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _shortDescCtrl,
                          maxLines: 2,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: strings.tr('short_desc'),
                          ),
                          validator: (val) =>
                              (val == null || val.trim().isEmpty)
                                  ? (hub.isArabic
                                      ? 'الوصف المختصر مطلوب'
                                      : 'Short description is required')
                                  : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: hub.categories.isNotEmpty
                                    ? _selectedCategoryId
                                    : null,
                                dropdownColor: AppColors.bgElevated,
                                decoration: InputDecoration(
                                  labelText: strings.tr('category'),
                                ),
                                items: hub.categories
                                    .map(
                                      (cat) => DropdownMenuItem(
                                        value: cat.id,
                                        child: Text(
                                          cat.localizedName(hub.isArabic),
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedCategoryId = val);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<ProjectStatus>(
                                value: _selectedStatus,
                                dropdownColor: AppColors.bgElevated,
                                decoration: InputDecoration(
                                  labelText: strings.tr('status'),
                                ),
                                items: ProjectStatus.values
                                    .map(
                                      (st) => DropdownMenuItem(
                                        value: st,
                                        child: Text(
                                          _statusLabel(strings, st),
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedStatus = val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _isFavorite,
                          activeColor: AppColors.purpleBright,
                          title: Text(
                            strings.tr('favorites'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onChanged: (val) =>
                              setState(() => _isFavorite = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // الروابط
                  SectionHeader(
                    title: strings.tr('links'),
                    actionLabel: strings.tr('add_link'),
                    onAction: () => _showLinkDialog(),
                  ),
                  const SizedBox(height: 12),
                  if (_links.isEmpty)
                    GlassCard(
                      child: Text(
                        strings.tr('no_links'),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ...List.generate(_links.length, (i) {
                      final link = _links[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.link_rounded,
                                color: AppColors.purpleBright,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      link.title,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      link.url,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppColors.purpleBright,
                                ),
                                onPressed: () =>
                                    _showLinkDialog(initial: link, index: i),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: AppColors.error,
                                ),
                                onPressed: () =>
                                    setState(() => _links.removeAt(i)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 20),

                  // التفاصيل الكاملة والملاحظات الخاصة
                  SectionHeader(
                    title: hub.isArabic
                        ? 'التفاصيل والملاحظات الخاصة'
                        : 'Details & Private Notes',
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _fullDetailsCtrl,
                          maxLines: 5,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: strings.tr('full_details'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 4,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: strings.tr('private_notes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveProject,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(
                      strings.tr('save'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

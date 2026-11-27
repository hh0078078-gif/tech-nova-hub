import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_strings.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/section_header.dart';
import '../models/category_model.dart';
import '../providers/hub_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showCategoryDialog(
    BuildContext context,
    HubProvider hub, {
    CategoryModel? existing,
  }) async {
    final strings = AppStrings(hub.langCode);
    final enController = TextEditingController(text: existing?.nameEn ?? '');
    final arController = TextEditingController(text: existing?.nameAr ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgElevated,
        title: Text(
          existing != null ? strings.tr('edit') : strings.tr('add_category'),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: arController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: hub.isArabic ? 'الاسم بالعربية' : 'Arabic Name',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: enController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                labelText: hub.isArabic ? 'الاسم بالإنجليزية' : 'English Name',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.tr('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final ar = arController.text.trim();
              final en = enController.text.trim();
              if (ar.isEmpty && en.isEmpty) return;

              if (existing != null) {
                await hub.renameCategory(
                  existing.copyWith(
                    nameAr: ar.isEmpty ? en : ar,
                    nameEn: en.isEmpty ? ar : en,
                  ),
                );
              } else {
                await hub.addCategory(nameEn: en, nameAr: ar);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(strings.tr('save')),
          ),
        ],
      ),
    );
  }

  Future<void> _handleExport(
    BuildContext context,
    HubProvider hub,
    AppStrings strings,
  ) async {
    try {
      final path = await hub.exportBackupFile();
      if (!context.mounted) return;
      if (path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${strings.tr('backup_exported')}: $path')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _handleImport(
    BuildContext context,
    HubProvider hub,
    AppStrings strings,
  ) async {
    try {
      final count = await hub.importBackupFile();
      if (!context.mounted || count < 0) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${strings.tr('backup_imported')} ($count)'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final strings = AppStrings(hub.langCode);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                strings.tr('settings'),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),

              // اللغة
              SectionHeader(title: strings.tr('language')),
              const SizedBox(height: 12),
              GlassCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.translate_rounded,
                      color: AppColors.purpleBright,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.tr('language'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            hub.isArabic
                                ? 'التبديل الفوري بين العربية والإنجليزية'
                                : 'Instant switch between Arabic and English',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                        ButtonSegment(value: 'en', label: Text('English')),
                      ],
                      selected: {hub.langCode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          hub.setLanguage(selection.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // إدارة التصنيفات
              SectionHeader(
                title: strings.tr('categories_manage'),
                actionLabel: strings.tr('add_category'),
                onAction: () => _showCategoryDialog(context, hub),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: hub.categories.map((cat) {
                    final canDelete = hub.categories.length > 1;
                    return ListTile(
                      leading: const Icon(
                        Icons.folder_rounded,
                        color: AppColors.purpleBright,
                      ),
                      title: Text(
                        cat.localizedName(hub.isArabic),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${cat.nameAr} • ${cat.nameEn}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: strings.tr('edit'),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: AppColors.purpleBright,
                            ),
                            onPressed: () =>
                                _showCategoryDialog(context, hub, existing: cat),
                          ),
                          if (canDelete)
                            IconButton(
                              tooltip: strings.tr('delete'),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 19,
                                color: AppColors.error,
                              ),
                              onPressed: () => hub.deleteCategory(cat.id),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 22),

              // النسخ الاحتياطي
              SectionHeader(title: strings.tr('backup_section')),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      hub.isArabic
                          ? 'صدّر نسخة احتياطية كاملة بصيغة JSON تحتوي على المشاريع والتصنيفات والصور المدمجة، أو استورد نسخة محفوظة مسبقاً.'
                          : 'Export a full JSON backup including projects, categories, and embedded images, or import a saved backup.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _handleExport(context, hub, strings),
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: Text(strings.tr('export_backup')),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _handleImport(context, hub, strings),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: Text(strings.tr('import_backup')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // حول التطبيق
              GlassCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.hub_rounded,
                      color: AppColors.purpleBright,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            hub.isArabic
                                ? AppConstants.appTaglineAr
                                : AppConstants.appTaglineEn,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

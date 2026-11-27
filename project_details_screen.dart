import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_strings.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glow_badge.dart';
import '../core/widgets/section_header.dart';
import '../models/project_link_model.dart';
import '../models/project_model.dart';
import '../providers/hub_provider.dart';
import '../services/media_service.dart';
import 'project_editor_screen.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final String projectId;

  const ProjectDetailsScreen({
    super.key,
    required this.projectId,
  });

  Color _statusColor(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.published:
        return AppColors.statusPublished;
      case ProjectStatus.inProgress:
        return AppColors.statusInProgress;
      case ProjectStatus.paused:
        return AppColors.statusPaused;
      case ProjectStatus.archived:
        return AppColors.statusArchived;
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

  IconData _linkIcon(String type) {
    switch (type) {
      case 'website':
        return Icons.language_rounded;
      case 'github':
        return Icons.code_rounded;
      case 'download':
        return Icons.download_rounded;
      case 'preview':
        return Icons.visibility_rounded;
      case 'social':
        return Icons.share_rounded;
      default:
        return Icons.link_rounded;
    }
  }

  Future<void> _openUrl(BuildContext context, String rawUrl, bool isArabic) async {
    final trimmed = rawUrl.trim();
    final normalized =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic ? 'تعذر فتح الرابط: $trimmed' : 'Unable to open link: $trimmed',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HubProvider hub,
    AppStrings strings,
    ProjectModel project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgElevated,
        title: Text(
          strings.tr('delete_confirm_title'),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          strings.tr('delete_confirm_body'),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.tr('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.tr('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await hub.deleteProject(project.id);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final strings = AppStrings(hub.langCode);
        ProjectModel? project;
        try {
          project = hub.allProjects.firstWhere((p) => p.id == projectId);
        } catch (_) {
          project = null;
        }

        if (project == null) {
          return Scaffold(
            backgroundColor: AppColors.bgVoid,
            appBar: AppBar(title: Text(strings.tr('details'))),
            body: Center(
              child: Text(
                strings.tr('no_projects'),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        final currentProject = project;
        final category = hub.categoryById(currentProject.categoryId);
        final imageBytes = MediaService.decodeBase64(currentProject.imageBase64);

        return Scaffold(
          backgroundColor: AppColors.bgVoid,
          appBar: AppBar(
            title: Text(currentProject.title),
            actions: [
              IconButton(
                tooltip: strings.tr('favorites'),
                icon: Icon(
                  currentProject.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: currentProject.isFavorite
                      ? Colors.amberAccent
                      : AppColors.textSecondary,
                ),
                onPressed: () => hub.toggleFavorite(currentProject.id),
              ),
              IconButton(
                tooltip: strings.tr('edit'),
                icon: const Icon(
                  Icons.edit_rounded,
                  color: AppColors.purpleBright,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ProjectEditorScreen(existingProject: currentProject),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: strings.tr('delete'),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
                onPressed: () =>
                    _confirmDelete(context, hub, strings, currentProject),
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
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GlassCard(
                  glow: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 92,
                          height: 92,
                          color: AppColors.bgVoid,
                          child: imageBytes != null
                              ? Image.memory(imageBytes, fit: BoxFit.cover)
                              : const Icon(
                                  Icons.hub_rounded,
                                  size: 40,
                                  color: AppColors.purpleBright,
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentProject.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              currentProject.shortDescription,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                GlowBadge(
                                  label: _statusLabel(
                                      strings, currentProject.status),
                                  color: _statusColor(currentProject.status),
                                ),
                                if (category != null)
                                  GlowBadge(
                                    label: category.localizedName(hub.isArabic),
                                    color: AppColors.purpleBright,
                                    icon: Icons.folder_rounded,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // الروابط
                SectionHeader(title: strings.tr('links')),
                const SizedBox(height: 12),
                if (currentProject.links.isEmpty)
                  GlassCard(
                    child: Text(
                      strings.tr('no_links'),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  ...currentProject.links.map(
                    (ProjectLinkModel link) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: () =>
                            _openUrl(context, link.url, hub.isArabic),
                        child: Row(
                          children: [
                            Icon(
                              _linkIcon(link.type),
                              color: AppColors.purpleBright,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    link.title,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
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
                              tooltip: hub.isArabic ? 'نسخ الرابط' : 'Copy Link',
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: link.url),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      hub.isArabic
                                          ? 'تم نسخ الرابط'
                                          : 'Link copied',
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 18,
                              color: AppColors.purpleBright,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                // التفاصيل الكاملة
                SectionHeader(title: strings.tr('full_details')),
                const SizedBox(height: 12),
                GlassCard(
                  child: SelectableText(
                    currentProject.fullDetails.trim().isEmpty
                        ? (hub.isArabic
                            ? 'لا توجد تفاصيل إضافية مسجلة.'
                            : 'No additional details recorded.')
                        : currentProject.fullDetails,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      height: 1.6,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // الملاحظات الخاصة
                SectionHeader(title: strings.tr('private_notes')),
                const SizedBox(height: 12),
                GlassCard(
                  child: SelectableText(
                    currentProject.privateNotes.trim().isEmpty
                        ? (hub.isArabic
                            ? 'لا توجد ملاحظات خاصة.'
                            : 'No private notes added.')
                        : currentProject.privateNotes,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

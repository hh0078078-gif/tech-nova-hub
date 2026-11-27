import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_strings.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glow_badge.dart';
import '../core/widgets/section_header.dart';
import '../models/project_model.dart';
import '../providers/hub_provider.dart';
import '../services/media_service.dart';
import 'project_details_screen.dart';

class DashboardScreen extends StatelessWidget {
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback onAddProject;

  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onAddProject,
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

  void _openDetails(BuildContext context, ProjectModel project) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProjectDetailsScreen(projectId: project.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final strings = AppStrings(hub.langCode);
        final width = MediaQuery.of(context).size.width;
        final crossAxisCount = width >= 1100 ? 6 : (width >= 600 ? 3 : 2);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.tr('dashboard'),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hub.isArabic
                              ? 'نظرة سريعة على حالة مشاريعك وروابطك وملاحظاتك'
                              : 'Quick overview of your projects, links, and notes',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (width < 820)
                    ElevatedButton.icon(
                      onPressed: onAddProject,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(strings.tr('add_project')),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // بطاقات الإحصائيات
              GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: [
                  _StatCard(
                    title: strings.tr('total_projects'),
                    value: hub.totalCount.toString(),
                    color: AppColors.purpleBright,
                    icon: Icons.layers_rounded,
                    glow: true,
                    onTap: () {
                      hub.resetFilters();
                      onNavigateTab(1);
                    },
                  ),
                  _StatCard(
                    title: strings.tr('published'),
                    value: hub.publishedCount.toString(),
                    color: AppColors.statusPublished,
                    icon: Icons.rocket_launch_rounded,
                    onTap: () {
                      hub.setStatusFilter(ProjectStatus.published);
                      onNavigateTab(1);
                    },
                  ),
                  _StatCard(
                    title: strings.tr('in_progress'),
                    value: hub.inProgressCount.toString(),
                    color: AppColors.statusInProgress,
                    icon: Icons.bolt_rounded,
                    onTap: () {
                      hub.setStatusFilter(ProjectStatus.inProgress);
                      onNavigateTab(1);
                    },
                  ),
                  _StatCard(
                    title: strings.tr('paused'),
                    value: hub.pausedCount.toString(),
                    color: AppColors.statusPaused,
                    icon: Icons.pause_circle_filled_rounded,
                    onTap: () {
                      hub.setStatusFilter(ProjectStatus.paused);
                      onNavigateTab(1);
                    },
                  ),
                  _StatCard(
                    title: strings.tr('archived'),
                    value: hub.archivedCount.toString(),
                    color: AppColors.statusArchived,
                    icon: Icons.inventory_2_rounded,
                    onTap: () {
                      hub.setStatusFilter(ProjectStatus.archived);
                      onNavigateTab(1);
                    },
                  ),
                  _StatCard(
                    title: strings.tr('favorites'),
                    value: hub.favoritesCount.toString(),
                    color: Colors.amberAccent,
                    icon: Icons.star_rounded,
                    onTap: () {
                      hub.setSortOrder(ProjectSortOrder.favoritesFirst);
                      onNavigateTab(1);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // شريط توزيع الحالات
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hub.isArabic
                          ? 'توزيع حالات المشاريع'
                          : 'Project Status Distribution',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _StatusBreakdownBar(hub: hub),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // مشاريع تحتاج لاستكمال
              SectionHeader(
                title: strings.tr('needs_completion'),
                actionLabel: strings.tr('projects'),
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 12),
              if (hub.needsCompletionProjects.isEmpty)
                GlassCard(
                  child: Text(
                    hub.isArabic
                        ? 'ممتاز! لا توجد مشاريع تحتاج لاستكمال حالياً.'
                        : 'Great! No projects need completion right now.',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ...hub.needsCompletionProjects.take(3).map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CompactProjectTile(
                          project: p,
                          hub: hub,
                          strings: strings,
                          statusColor: _statusColor(p.status),
                          statusLabel: _statusLabel(strings, p.status),
                          onTap: () => _openDetails(context, p),
                        ),
                      ),
                    ),

              const SizedBox(height: 20),

              // آخر المشاريع المضافة
              SectionHeader(
                title: strings.tr('recent_projects'),
                actionLabel: strings.tr('projects'),
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 12),
              if (hub.recentProjects.isEmpty)
                GlassCard(
                  child: Text(
                    strings.tr('no_projects'),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ...hub.recentProjects.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CompactProjectTile(
                          project: p,
                          hub: hub,
                          strings: strings,
                          statusColor: _statusColor(p.status),
                          statusLabel: _statusLabel(strings, p.status),
                          onTap: () => _openDetails(context, p),
                        ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  final bool glow;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
    this.glow = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      glow: glow,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 18, color: color),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBreakdownBar extends StatelessWidget {
  final HubProvider hub;

  const _StatusBreakdownBar({required this.hub});

  @override
  Widget build(BuildContext context) {
    final total = hub.totalCount == 0 ? 1 : hub.totalCount;
    final segments = [
      (hub.publishedCount, AppColors.statusPublished),
      (hub.inProgressCount, AppColors.statusInProgress),
      (hub.pausedCount, AppColors.statusPaused),
      (hub.archivedCount, AppColors.statusArchived),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 12,
        color: AppColors.bgVoid,
        child: Row(
          children: segments.map((seg) {
            if (seg.$1 == 0) return const SizedBox.shrink();
            return Expanded(
              flex: ((seg.$1 / total) * 1000).round().clamp(1, 1000),
              child: Container(color: seg.$2),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _CompactProjectTile extends StatelessWidget {
  final ProjectModel project;
  final HubProvider hub;
  final AppStrings strings;
  final Color statusColor;
  final String statusLabel;
  final VoidCallback onTap;

  const _CompactProjectTile({
    required this.project,
    required this.hub,
    required this.strings,
    required this.statusColor,
    required this.statusLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageBytes = MediaService.decodeBase64(project.imageBase64);
    final category = hub.categoryById(project.categoryId);

    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 54,
              height: 54,
              color: AppColors.bgVoid,
              child: imageBytes != null
                  ? Image.memory(imageBytes, fit: BoxFit.cover)
                  : const Icon(
                      Icons.code_rounded,
                      color: AppColors.purpleBright,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (project.isFavorite)
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: Colors.amberAccent,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  project.shortDescription,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    GlowBadge(label: statusLabel, color: statusColor),
                    if (category != null)
                      GlowBadge(
                        label: category.localizedName(hub.isArabic),
                        color: AppColors.purpleBright,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

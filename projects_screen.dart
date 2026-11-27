import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/localization/app_strings.dart';
import '../core/widgets/glass_card.dart';
import '../core/widgets/glow_badge.dart';
import '../models/project_model.dart';
import '../providers/hub_provider.dart';
import '../services/media_service.dart';
import 'project_details_screen.dart';

class ProjectsScreen extends StatefulWidget {
  final VoidCallback onAddProject;

  const ProjectsScreen({
    super.key,
    required this.onAddProject,
  });

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final strings = AppStrings(hub.langCode);
        final projects = hub.filteredProjects;
        final width = MediaQuery.of(context).size.width;
        final gridCount = width >= 1150 ? 3 : (width >= 720 ? 2 : 1);

        if (_searchController.text != hub.searchQuery) {
          _searchController.text = hub.searchQuery;
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: _searchController.text.length),
          );
        }

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.tr('projects'),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      _SortDropdown(hub: hub, strings: strings),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: widget.onAddProject,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(strings.tr('add_project')),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // حقل البحث
              TextField(
                controller: _searchController,
                onChanged: hub.setSearchQuery,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: strings.tr('search_hint'),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.purpleBright,
                  ),
                  suffixIcon: hub.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            hub.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),

              // فلتر التصنيفات
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChipItem(
                      label: strings.tr('all_categories'),
                      selected: hub.selectedCategoryId == 'all',
                      onTap: () => hub.setCategoryFilter('all'),
                    ),
                    ...hub.categories.map(
                      (cat) => _FilterChipItem(
                        label: cat.localizedName(hub.isArabic),
                        selected: hub.selectedCategoryId == cat.id,
                        onTap: () => hub.setCategoryFilter(cat.id),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // فلتر الحالات
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChipItem(
                      label: strings.tr('all_statuses'),
                      selected: hub.selectedStatus == null,
                      onTap: () => hub.setStatusFilter(null),
                    ),
                    ...ProjectStatus.values.map(
                      (st) => _FilterChipItem(
                        label: _statusLabel(strings, st),
                        selected: hub.selectedStatus == st,
                        onTap: () => hub.setStatusFilter(st),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // قائمة المشاريع
              if (projects.isEmpty)
                GlassCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.folder_open_rounded,
                        size: 42,
                        color: AppColors.purpleBright,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        strings.tr('no_projects'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: hub.resetFilters,
                        child: Text(
                          hub.isArabic ? 'إعادة ضبط الفلاتر' : 'Reset Filters',
                        ),
                      ),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: projects.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCount,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: gridCount == 1 ? 2.15 : 1.38,
                  ),
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final category = hub.categoryById(project.categoryId);
                    final imageBytes =
                        MediaService.decodeBase64(project.imageBase64);

                    return GlassCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProjectDetailsScreen(projectId: project.id),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  color: AppColors.bgVoid,
                                  child: imageBytes != null
                                      ? Image.memory(
                                          imageBytes,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.terminal_rounded,
                                          color: AppColors.purpleBright,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      project.title,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (category != null)
                                      Text(
                                        category.localizedName(hub.isArabic),
                                        style: const TextStyle(
                                          color: AppColors.purpleBright,
                               

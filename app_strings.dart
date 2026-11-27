class AppStrings {
  final String langCode;

  const AppStrings(this.langCode);

  bool get isArabic => langCode == 'ar';

  String tr(String key) {
    final map = isArabic ? _ar : _en;
    return map[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _ar = {
    'app_name': 'TECH NOVA HUB',
    'dashboard': 'لوحة التحكم',
    'projects': 'مكتبة المشاريع',
    'settings': 'الإعدادات والنسخ الاحتياطي',
    'add_project': 'إضافة مشروع',
    'edit_project': 'تعديل المشروع',
    'delete_project': 'حذف المشروع',
    'total_projects': 'إجمالي المشاريع',
    'published': 'منشور',
    'in_progress': 'قيد التطوير',
    'paused': 'متوقف',
    'archived': 'مؤرشف',
    'recent_projects': 'آخر المشاريع المضافة',
    'needs_completion': 'مشاريع تحتاج لاستكمال',
    'favorites': 'المفضلة',
    'search_hint': 'ابحث باسم المشروع أو الوصف...',
    'all_categories': 'كل التصنيفات',
    'all_statuses': 'كل الحالات',
    'categories': 'إدارة التصنيفات',
    'add_category': 'إضافة تصنيف',
    'links': 'روابط المشروع',
    'private_notes': 'ملاحظات خاصة',
    'full_details': 'التفاصيل الكاملة',
    'export_backup': 'تصدير نسخة احتياطية',
    'import_backup': 'استيراد نسخة احتياطية',
    'language': 'لغة التطبيق',
    'save': 'حفظ',
    'cancel': 'إلغاء',
    'open_link': 'فتح الرابط',
    'last_updated': 'آخر تحديث',
    'no_projects': 'لا توجد مشاريع مطابقة حالياً. ابدأ بإضافة أول مشروع لك.',
  };

  static const Map<String, String> _en = {
    'app_name': 'TECH NOVA HUB',
    'dashboard': 'Dashboard',
    'projects': 'Projects Library',
    'settings': 'Settings & Backup',
    'add_project': 'Add Project',
    'edit_project': 'Edit Project',
    'delete_project': 'Delete Project',
    'total_projects': 'Total Projects',
    'published': 'Published',
    'in_progress': 'In Progress',
    'paused': 'Paused',
    'archived': 'Archived',
    'recent_projects': 'Recently Added',
    'needs_completion': 'Needs Completion',
    'favorites': 'Favorites',
    'search_hint': 'Search by project title or description...',
    'all_categories': 'All Categories',
    'all_statuses': 'All Statuses',
    'categories': 'Categories',
    'add_category': 'Add Category',
    'links': 'Project Links',
    'private_notes': 'Private Notes',
    'full_details': 'Full Details',
    'export_backup': 'Export Backup',
    'import_backup': 'Import Backup',
    'language': 'Application Language',
    'save': 'Save',
    'cancel': 'Cancel',
    'open_link': 'Open Link',
    'last_updated': 'Last Updated',
    'no_projects': 'No matching projects found. Start by adding your first project.',
  };
}

class AppConstants {
  AppConstants._();

  static const String appName = 'TECH NOVA HUB';
  static const String appTaglineEn = 'Your Digital Projects Universe';
  static const String appTaglineAr = 'عالم مشاريعك الرقمية المتكامل';

  // أسماء صناديق Hive للتخزين المحلي
  static const String projectsBox = 'tnh_projects_box';
  static const String categoriesBox = 'tnh_categories_box';
  static const String settingsBox = 'tnh_settings_box';

  // مفاتيح الإعدادات المحلية
  static const String langKey = 'language_code';
  static const String initializedKey = 'defaults_initialized';

  // عرض الشاشة الفاصل بين واجهة الحاسوب والهاتف
  static const double desktopBreakpoint = 820.0;

  // التصنيفات الافتراضية عند تشغيل التطبيق لأول مرة
  static const List> defaultCategories = [
    {'id': 'cat_websites', 'en': 'Websites', 'ar': 'مواقع ويب'},
    {'id': 'cat_apps', 'en': 'Applications', 'ar': 'تطبيقات'},
    {'id': 'cat_programming', 'en': 'Programming', 'ar': 'برمجة وأدوات'},
    {'id': 'cat_games', 'en': 'Games', 'ar': 'ألعاب'},
    {'id': 'cat_ai', 'en': 'AI Tools', 'ar': 'أوات الذكاء الاصطناعي'},
    {'id': 'cat_education', 'en': 'Education', 'ar': 'تعليم'},
    {'id': 'cat_experiments', 'en': 'Experiments', 'ar': 'تجارب ومختبر'},
  ];
}

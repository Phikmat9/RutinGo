/// Konstanta string dan nilai global untuk aplikasi RutinGo
class AppConstants {
  // Database
  static const String dbName = 'rutingo.db';
  static const int dbVersion = 1;

  // Table names
  static const String tableSchedules = 'schedules';
  static const String tableScheduleItems = 'schedule_items';
  static const String tableNotes = 'notes';
  static const String tableActivityLogs = 'activity_logs';
  static const String tableScheduleTemplates = 'schedule_templates';
  static const String tableUserSettings = 'user_settings';

  // Notification channels
  static const String alarmChannelId = 'alarm_channel';
  static const String alarmChannelName = 'Alarm Kegiatan';

  static const String reminderChannelId = 'reminder_channel';
  static const String reminderChannelName = 'Reminder';

  static const String motivationChannelId = 'motivation_channel';
  static const String motivationChannelName = 'Motivasi';

  static const String streakChannelId = 'streak_channel';
  static const String streakChannelName = 'Streak Alert';

  // Activity log statuses
  static const String statusDone = 'done';
  static const String statusSkipped = 'skipped';
  static const String statusMissed = 'missed';

  // Time format
  static const String timeFormat = 'HH:mm';
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm:ss';

  // Preferences
  static const String prefTheme = 'theme';
  static const String prefNotificationSound = 'notification_sound';
  static const String prefNotificationReminder = 'notification_reminder';
  static const String prefMotivationalNotif = 'motivational_notif_enabled';
  static const String prefStreakCount = 'streak_count';
  static const String prefBestStreak = 'best_streak';

  // Motivational notification times
  static const int motivationalNotifFirstHour = 20; // 8 PM
  static const int motivationalNotifSecondHour = 22; // 10 PM
  static const int streakResetHour = 0; // Midnight

  // Default values
  static const int defaultReminderMinutes = 10;
  static const int defaultDurationMinutes = 30;
  static const int remindersBeforeActivity = 10; // Max 10 menit sebelum
  static const int undoTundaDurationMinutes = 10;

  // Days of week (0 = Monday, 6 = Sunday)
  static const List<String> daysOfWeek = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> daysOfWeekShort = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  // Template categories
  static const String categorySpiritual = 'ibadah';
  static const String categoryFitness = 'olahraga';
  static const String categoryHealth = 'kesehatan';
  static const String categoryProductivity = 'produktivitas';
  static const String categoryGeneral = 'umum';

  // Milestone streaks
  static const List<int> streakMilestones = [7, 30, 100];
}

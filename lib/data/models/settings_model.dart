/// App settings model (singleton).
class SettingsModel {
  SettingsModel({
    this.reciterId = 'mishary',
    this.arabicFont = 'ScheherazadeNew',
    this.arabicFontScale = 1.0,
    this.themeMode = 'system',
    this.language = 'en',
    this.showTranslation = true,
    this.notificationsEnabled = false,
    this.notificationTimeMinutes = 420, // 07:00
    this.playbackSpeed = 1.0,
    this.repeatMode = 'none',
    this.allowCellularDownload = false,
    this.morningAzkarEnabled = false,
    this.morningAzkarTime = 360,
    this.eveningAzkarEnabled = false,
    this.eveningAzkarTime = 1020,
  });

  String reciterId;
  String arabicFont;
  double arabicFontScale;
  String themeMode;
  String language;
  bool showTranslation;
  bool notificationsEnabled;
  int notificationTimeMinutes;
  double playbackSpeed;
  String repeatMode;
  bool allowCellularDownload;
  bool morningAzkarEnabled;
  int morningAzkarTime;
  bool eveningAzkarEnabled;
  int eveningAzkarTime;

  factory SettingsModel.fromJson(Map<String, dynamic> j) => SettingsModel(
        reciterId: (j['reciterId'] as String?) ?? 'mishary',
        arabicFont: (j['arabicFont'] as String?) ?? 'ScheherazadeNew',
        arabicFontScale: (j['arabicFontScale'] as num?)?.toDouble() ?? 1.0,
        themeMode: (j['themeMode'] as String?) ?? 'system',
        language: (j['language'] as String?) ?? 'en',
        showTranslation: (j['showTranslation'] as bool?) ?? true,
        notificationsEnabled: (j['notificationsEnabled'] as bool?) ?? false,
        notificationTimeMinutes: (j['notificationTimeMinutes'] as int?) ?? 420,
        playbackSpeed: (j['playbackSpeed'] as num?)?.toDouble() ?? 1.0,
        repeatMode: (j['repeatMode'] as String?) ?? 'none',
        allowCellularDownload: (j['allowCellularDownload'] as bool?) ?? false,
        morningAzkarEnabled: (j['morningAzkarEnabled'] as bool?) ?? false,
        morningAzkarTime: (j['morningAzkarTime'] as int?) ?? 360,
        eveningAzkarEnabled: (j['eveningAzkarEnabled'] as bool?) ?? false,
        eveningAzkarTime: (j['eveningAzkarTime'] as int?) ?? 1020,
      );

  Map<String, dynamic> toJson() => {
        'reciterId': reciterId,
        'arabicFont': arabicFont,
        'arabicFontScale': arabicFontScale,
        'themeMode': themeMode,
        'language': language,
        'showTranslation': showTranslation,
        'notificationsEnabled': notificationsEnabled,
        'notificationTimeMinutes': notificationTimeMinutes,
        'playbackSpeed': playbackSpeed,
        'repeatMode': repeatMode,
        'allowCellularDownload': allowCellularDownload,
        'morningAzkarEnabled': morningAzkarEnabled,
        'morningAzkarTime': morningAzkarTime,
        'eveningAzkarEnabled': eveningAzkarEnabled,
        'eveningAzkarTime': eveningAzkarTime,
      };
}

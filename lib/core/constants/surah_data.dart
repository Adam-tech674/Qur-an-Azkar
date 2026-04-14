/// Revelation type of a Surah.
enum RevelationType { meccan, medinan }

/// Lightweight static surah metadata record.
class SurahMeta {
  const SurahMeta({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.nameEnTrans,
    required this.ayahCount,
    required this.juz,
    required this.revelation,
  });

  final int number;

  /// Arabic name (e.g. الفاتحة)
  final String nameAr;

  /// English name (e.g. Al-Fatiha)
  final String nameEn;

  /// English translation of meaning (e.g. The Opening)
  final String nameEnTrans;

  final int ayahCount;

  /// Starting juz (1-indexed)
  final int juz;

  final RevelationType revelation;

  bool get isMeccan => revelation == RevelationType.meccan;
}

/// All 114 surahs in order.
class SurahData {
  SurahData._();

  static const List<SurahMeta> all = [
    SurahMeta(number: 1, nameAr: 'الفاتحة', nameEn: 'Al-Fatiha', nameEnTrans: 'The Opening', ayahCount: 7, juz: 1, revelation: RevelationType.meccan),
    SurahMeta(number: 2, nameAr: 'البقرة', nameEn: 'Al-Baqara', nameEnTrans: 'The Cow', ayahCount: 286, juz: 1, revelation: RevelationType.medinan),
    SurahMeta(number: 3, nameAr: 'آل عمران', nameEn: "Ali 'Imran", nameEnTrans: 'Family of Imran', ayahCount: 200, juz: 3, revelation: RevelationType.medinan),
    SurahMeta(number: 4, nameAr: 'النساء', nameEn: "An-Nisa'", nameEnTrans: 'The Women', ayahCount: 176, juz: 4, revelation: RevelationType.medinan),
    SurahMeta(number: 5, nameAr: 'المائدة', nameEn: 'Al-Ma\'ida', nameEnTrans: 'The Table', ayahCount: 120, juz: 6, revelation: RevelationType.medinan),
    SurahMeta(number: 6, nameAr: 'الأنعام', nameEn: "Al-An'am", nameEnTrans: 'The Cattle', ayahCount: 165, juz: 7, revelation: RevelationType.meccan),
    SurahMeta(number: 7, nameAr: 'الأعراف', nameEn: "Al-A'raf", nameEnTrans: 'The Heights', ayahCount: 206, juz: 8, revelation: RevelationType.meccan),
    SurahMeta(number: 8, nameAr: 'الأنفال', nameEn: 'Al-Anfal', nameEnTrans: 'The Spoils of War', ayahCount: 75, juz: 9, revelation: RevelationType.medinan),
    SurahMeta(number: 9, nameAr: 'التوبة', nameEn: 'At-Tawba', nameEnTrans: 'The Repentance', ayahCount: 129, juz: 10, revelation: RevelationType.medinan),
    SurahMeta(number: 10, nameAr: 'يونس', nameEn: 'Yunus', nameEnTrans: 'Jonah', ayahCount: 109, juz: 11, revelation: RevelationType.meccan),
    SurahMeta(number: 11, nameAr: 'هود', nameEn: 'Hud', nameEnTrans: 'Hud', ayahCount: 123, juz: 11, revelation: RevelationType.meccan),
    SurahMeta(number: 12, nameAr: 'يوسف', nameEn: 'Yusuf', nameEnTrans: 'Joseph', ayahCount: 111, juz: 12, revelation: RevelationType.meccan),
    SurahMeta(number: 13, nameAr: 'الرعد', nameEn: "Ar-Ra'd", nameEnTrans: 'The Thunder', ayahCount: 43, juz: 13, revelation: RevelationType.medinan),
    SurahMeta(number: 14, nameAr: 'إبراهيم', nameEn: 'Ibrahim', nameEnTrans: 'Abraham', ayahCount: 52, juz: 13, revelation: RevelationType.meccan),
    SurahMeta(number: 15, nameAr: 'الحجر', nameEn: 'Al-Hijr', nameEnTrans: 'The Rocky Tract', ayahCount: 99, juz: 14, revelation: RevelationType.meccan),
    SurahMeta(number: 16, nameAr: 'النحل', nameEn: 'An-Nahl', nameEnTrans: 'The Bee', ayahCount: 128, juz: 14, revelation: RevelationType.meccan),
    SurahMeta(number: 17, nameAr: 'الإسراء', nameEn: "Al-Isra'", nameEnTrans: 'The Night Journey', ayahCount: 111, juz: 15, revelation: RevelationType.meccan),
    SurahMeta(number: 18, nameAr: 'الكهف', nameEn: 'Al-Kahf', nameEnTrans: 'The Cave', ayahCount: 110, juz: 15, revelation: RevelationType.meccan),
    SurahMeta(number: 19, nameAr: 'مريم', nameEn: 'Maryam', nameEnTrans: 'Mary', ayahCount: 98, juz: 16, revelation: RevelationType.meccan),
    SurahMeta(number: 20, nameAr: 'طه', nameEn: 'Ta-Ha', nameEnTrans: 'Ta-Ha', ayahCount: 135, juz: 16, revelation: RevelationType.meccan),
    SurahMeta(number: 21, nameAr: 'الأنبياء', nameEn: "Al-Anbiya'", nameEnTrans: 'The Prophets', ayahCount: 112, juz: 17, revelation: RevelationType.meccan),
    SurahMeta(number: 22, nameAr: 'الحج', nameEn: 'Al-Hajj', nameEnTrans: 'The Pilgrimage', ayahCount: 78, juz: 17, revelation: RevelationType.medinan),
    SurahMeta(number: 23, nameAr: 'المؤمنون', nameEn: "Al-Mu'minun", nameEnTrans: 'The Believers', ayahCount: 118, juz: 18, revelation: RevelationType.meccan),
    SurahMeta(number: 24, nameAr: 'النور', nameEn: 'An-Nur', nameEnTrans: 'The Light', ayahCount: 64, juz: 18, revelation: RevelationType.medinan),
    SurahMeta(number: 25, nameAr: 'الفرقان', nameEn: 'Al-Furqan', nameEnTrans: 'The Criterion', ayahCount: 77, juz: 18, revelation: RevelationType.meccan),
    SurahMeta(number: 26, nameAr: 'الشعراء', nameEn: "Ash-Shu'ara'", nameEnTrans: 'The Poets', ayahCount: 227, juz: 19, revelation: RevelationType.meccan),
    SurahMeta(number: 27, nameAr: 'النمل', nameEn: 'An-Naml', nameEnTrans: 'The Ant', ayahCount: 93, juz: 19, revelation: RevelationType.meccan),
    SurahMeta(number: 28, nameAr: 'القصص', nameEn: 'Al-Qasas', nameEnTrans: 'The Stories', ayahCount: 88, juz: 20, revelation: RevelationType.meccan),
    SurahMeta(number: 29, nameAr: 'العنكبوت', nameEn: 'Al-Ankabut', nameEnTrans: 'The Spider', ayahCount: 69, juz: 20, revelation: RevelationType.meccan),
    SurahMeta(number: 30, nameAr: 'الروم', nameEn: 'Ar-Rum', nameEnTrans: 'The Romans', ayahCount: 60, juz: 21, revelation: RevelationType.meccan),
    SurahMeta(number: 31, nameAr: 'لقمان', nameEn: 'Luqman', nameEnTrans: 'Luqman', ayahCount: 34, juz: 21, revelation: RevelationType.meccan),
    SurahMeta(number: 32, nameAr: 'السجدة', nameEn: 'As-Sajda', nameEnTrans: 'The Prostration', ayahCount: 30, juz: 21, revelation: RevelationType.meccan),
    SurahMeta(number: 33, nameAr: 'الأحزاب', nameEn: 'Al-Ahzab', nameEnTrans: 'The Combined Forces', ayahCount: 73, juz: 21, revelation: RevelationType.medinan),
    SurahMeta(number: 34, nameAr: 'سبأ', nameEn: "Saba'", nameEnTrans: 'Sheba', ayahCount: 54, juz: 22, revelation: RevelationType.meccan),
    SurahMeta(number: 35, nameAr: 'فاطر', nameEn: 'Fatir', nameEnTrans: 'Originator', ayahCount: 45, juz: 22, revelation: RevelationType.meccan),
    SurahMeta(number: 36, nameAr: 'يس', nameEn: 'Ya-Sin', nameEnTrans: 'Ya Sin', ayahCount: 83, juz: 22, revelation: RevelationType.meccan),
    SurahMeta(number: 37, nameAr: 'الصافات', nameEn: 'As-Saffat', nameEnTrans: 'Those Ranged in Ranks', ayahCount: 182, juz: 23, revelation: RevelationType.meccan),
    SurahMeta(number: 38, nameAr: 'ص', nameEn: 'Sad', nameEnTrans: 'The Letter Sad', ayahCount: 88, juz: 23, revelation: RevelationType.meccan),
    SurahMeta(number: 39, nameAr: 'الزمر', nameEn: 'Az-Zumar', nameEnTrans: 'The Troops', ayahCount: 75, juz: 23, revelation: RevelationType.meccan),
    SurahMeta(number: 40, nameAr: 'غافر', nameEn: 'Ghafir', nameEnTrans: 'The Forgiver', ayahCount: 85, juz: 24, revelation: RevelationType.meccan),
    SurahMeta(number: 41, nameAr: 'فصلت', nameEn: 'Fussilat', nameEnTrans: 'Explained in Detail', ayahCount: 54, juz: 24, revelation: RevelationType.meccan),
    SurahMeta(number: 42, nameAr: 'الشورى', nameEn: 'Ash-Shura', nameEnTrans: 'The Consultation', ayahCount: 53, juz: 25, revelation: RevelationType.meccan),
    SurahMeta(number: 43, nameAr: 'الزخرف', nameEn: 'Az-Zukhruf', nameEnTrans: 'The Ornaments of Gold', ayahCount: 89, juz: 25, revelation: RevelationType.meccan),
    SurahMeta(number: 44, nameAr: 'الدخان', nameEn: 'Ad-Dukhan', nameEnTrans: 'The Smoke', ayahCount: 59, juz: 25, revelation: RevelationType.meccan),
    SurahMeta(number: 45, nameAr: 'الجاثية', nameEn: 'Al-Jathiya', nameEnTrans: 'The Crouching', ayahCount: 37, juz: 25, revelation: RevelationType.meccan),
    SurahMeta(number: 46, nameAr: 'الأحقاف', nameEn: 'Al-Ahqaf', nameEnTrans: 'The Wind-Curved Sand Dunes', ayahCount: 35, juz: 26, revelation: RevelationType.meccan),
    SurahMeta(number: 47, nameAr: 'محمد', nameEn: 'Muhammad', nameEnTrans: 'Muhammad', ayahCount: 38, juz: 26, revelation: RevelationType.medinan),
    SurahMeta(number: 48, nameAr: 'الفتح', nameEn: 'Al-Fath', nameEnTrans: 'The Victory', ayahCount: 29, juz: 26, revelation: RevelationType.medinan),
    SurahMeta(number: 49, nameAr: 'الحجرات', nameEn: 'Al-Hujurat', nameEnTrans: 'The Rooms', ayahCount: 18, juz: 26, revelation: RevelationType.medinan),
    SurahMeta(number: 50, nameAr: 'ق', nameEn: 'Qaf', nameEnTrans: 'Qaf', ayahCount: 45, juz: 26, revelation: RevelationType.meccan),
    SurahMeta(number: 51, nameAr: 'الذاريات', nameEn: 'Adh-Dhariyat', nameEnTrans: 'The Winnowing Winds', ayahCount: 60, juz: 26, revelation: RevelationType.meccan),
    SurahMeta(number: 52, nameAr: 'الطور', nameEn: 'At-Tur', nameEnTrans: 'The Mount', ayahCount: 49, juz: 27, revelation: RevelationType.meccan),
    SurahMeta(number: 53, nameAr: 'النجم', nameEn: 'An-Najm', nameEnTrans: 'The Star', ayahCount: 62, juz: 27, revelation: RevelationType.meccan),
    SurahMeta(number: 54, nameAr: 'القمر', nameEn: 'Al-Qamar', nameEnTrans: 'The Moon', ayahCount: 55, juz: 27, revelation: RevelationType.meccan),
    SurahMeta(number: 55, nameAr: 'الرحمن', nameEn: 'Ar-Rahman', nameEnTrans: 'The Beneficent', ayahCount: 78, juz: 27, revelation: RevelationType.medinan),
    SurahMeta(number: 56, nameAr: 'الواقعة', nameEn: "Al-Waqi'a", nameEnTrans: 'The Inevitable', ayahCount: 96, juz: 27, revelation: RevelationType.meccan),
    SurahMeta(number: 57, nameAr: 'الحديد', nameEn: 'Al-Hadid', nameEnTrans: 'The Iron', ayahCount: 29, juz: 27, revelation: RevelationType.medinan),
    SurahMeta(number: 58, nameAr: 'المجادلة', nameEn: 'Al-Mujadila', nameEnTrans: 'The Pleading Woman', ayahCount: 22, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 59, nameAr: 'الحشر', nameEn: 'Al-Hashr', nameEnTrans: 'The Exile', ayahCount: 24, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 60, nameAr: 'الممتحنة', nameEn: 'Al-Mumtahana', nameEnTrans: 'She That is to be Examined', ayahCount: 13, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 61, nameAr: 'الصف', nameEn: 'As-Saf', nameEnTrans: 'The Ranks', ayahCount: 14, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 62, nameAr: 'الجمعة', nameEn: "Al-Jumu'a", nameEnTrans: 'The Congregation, Friday', ayahCount: 11, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 63, nameAr: 'المنافقون', nameEn: 'Al-Munafiqun', nameEnTrans: 'The Hypocrites', ayahCount: 11, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 64, nameAr: 'التغابن', nameEn: 'At-Taghabun', nameEnTrans: 'The Mutual Disillusion', ayahCount: 18, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 65, nameAr: 'الطلاق', nameEn: 'At-Talaq', nameEnTrans: 'The Divorce', ayahCount: 12, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 66, nameAr: 'التحريم', nameEn: 'At-Tahrim', nameEnTrans: 'The Prohibition', ayahCount: 12, juz: 28, revelation: RevelationType.medinan),
    SurahMeta(number: 67, nameAr: 'الملك', nameEn: 'Al-Mulk', nameEnTrans: 'The Sovereignty', ayahCount: 30, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 68, nameAr: 'القلم', nameEn: 'Al-Qalam', nameEnTrans: 'The Pen', ayahCount: 52, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 69, nameAr: 'الحاقة', nameEn: 'Al-Haaqqa', nameEnTrans: 'The Reality', ayahCount: 52, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 70, nameAr: 'المعارج', nameEn: "Al-Ma'arij", nameEnTrans: 'The Ascending Stairways', ayahCount: 44, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 71, nameAr: 'نوح', nameEn: 'Nuh', nameEnTrans: 'Noah', ayahCount: 28, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 72, nameAr: 'الجن', nameEn: 'Al-Jinn', nameEnTrans: 'The Jinn', ayahCount: 28, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 73, nameAr: 'المزمل', nameEn: 'Al-Muzzammil', nameEnTrans: 'The Enshrouded One', ayahCount: 20, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 74, nameAr: 'المدثر', nameEn: 'Al-Muddaththir', nameEnTrans: 'The Cloaked One', ayahCount: 56, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 75, nameAr: 'القيامة', nameEn: 'Al-Qiyama', nameEnTrans: 'The Resurrection', ayahCount: 40, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 76, nameAr: 'الإنسان', nameEn: 'Al-Insan', nameEnTrans: 'The Human', ayahCount: 31, juz: 29, revelation: RevelationType.medinan),
    SurahMeta(number: 77, nameAr: 'المرسلات', nameEn: 'Al-Mursalat', nameEnTrans: 'The Emissaries', ayahCount: 50, juz: 29, revelation: RevelationType.meccan),
    SurahMeta(number: 78, nameAr: 'النبأ', nameEn: "An-Naba'", nameEnTrans: 'The Tidings', ayahCount: 40, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 79, nameAr: 'النازعات', nameEn: "An-Nazi'at", nameEnTrans: 'Those Who Drag Forth', ayahCount: 46, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 80, nameAr: 'عبس', nameEn: 'Abasa', nameEnTrans: 'He Frowned', ayahCount: 42, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 81, nameAr: 'التكوير', nameEn: 'At-Takwir', nameEnTrans: 'The Overthrowing', ayahCount: 29, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 82, nameAr: 'الإنفطار', nameEn: 'Al-Infitar', nameEnTrans: 'The Cleaving', ayahCount: 19, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 83, nameAr: 'المطففين', nameEn: 'Al-Mutaffifin', nameEnTrans: 'The Defrauding', ayahCount: 36, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 84, nameAr: 'الإنشقاق', nameEn: 'Al-Inshiqaq', nameEnTrans: 'The Sundering', ayahCount: 25, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 85, nameAr: 'البروج', nameEn: 'Al-Buruj', nameEnTrans: 'The Mansions of the Stars', ayahCount: 22, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 86, nameAr: 'الطارق', nameEn: 'At-Tariq', nameEnTrans: 'The Nightcommer', ayahCount: 17, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 87, nameAr: 'الأعلى', nameEn: "Al-A'la", nameEnTrans: 'The Most High', ayahCount: 19, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 88, nameAr: 'الغاشية', nameEn: 'Al-Ghashiya', nameEnTrans: 'The Overwhelming', ayahCount: 26, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 89, nameAr: 'الفجر', nameEn: 'Al-Fajr', nameEnTrans: 'The Dawn', ayahCount: 30, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 90, nameAr: 'البلد', nameEn: 'Al-Balad', nameEnTrans: 'The City', ayahCount: 20, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 91, nameAr: 'الشمس', nameEn: 'Ash-Shams', nameEnTrans: 'The Sun', ayahCount: 15, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 92, nameAr: 'الليل', nameEn: 'Al-Layl', nameEnTrans: 'The Night', ayahCount: 21, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 93, nameAr: 'الضحى', nameEn: 'Ad-Duha', nameEnTrans: 'The Morning Hours', ayahCount: 11, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 94, nameAr: 'الشرح', nameEn: 'Ash-Sharh', nameEnTrans: 'The Relief', ayahCount: 8, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 95, nameAr: 'التين', nameEn: 'At-Tin', nameEnTrans: 'The Fig', ayahCount: 8, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 96, nameAr: 'العلق', nameEn: 'Al-Alaq', nameEnTrans: 'The Clot', ayahCount: 19, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 97, nameAr: 'القدر', nameEn: 'Al-Qadr', nameEnTrans: 'The Power', ayahCount: 5, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 98, nameAr: 'البينة', nameEn: 'Al-Bayyina', nameEnTrans: 'The Clear Proof', ayahCount: 8, juz: 30, revelation: RevelationType.medinan),
    SurahMeta(number: 99, nameAr: 'الزلزلة', nameEn: 'Az-Zalzala', nameEnTrans: 'The Earthquake', ayahCount: 8, juz: 30, revelation: RevelationType.medinan),
    SurahMeta(number: 100, nameAr: 'العاديات', nameEn: 'Al-Adiyat', nameEnTrans: 'The Courser', ayahCount: 11, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 101, nameAr: 'القارعة', nameEn: "Al-Qari'a", nameEnTrans: 'The Calamity', ayahCount: 11, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 102, nameAr: 'التكاثر', nameEn: 'At-Takathur', nameEnTrans: 'The Rivalry in World Increase', ayahCount: 8, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 103, nameAr: 'العصر', nameEn: "Al-'Asr", nameEnTrans: 'The Declining Day', ayahCount: 3, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 104, nameAr: 'الهمزة', nameEn: 'Al-Humaza', nameEnTrans: 'The Traducer', ayahCount: 9, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 105, nameAr: 'الفيل', nameEn: 'Al-Fil', nameEnTrans: 'The Elephant', ayahCount: 5, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 106, nameAr: 'قريش', nameEn: 'Quraysh', nameEnTrans: 'Quraysh', ayahCount: 4, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 107, nameAr: 'الماعون', nameEn: "Al-Ma'un", nameEnTrans: 'The Small Kindnesses', ayahCount: 7, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 108, nameAr: 'الكوثر', nameEn: 'Al-Kawthar', nameEnTrans: 'The Abundance', ayahCount: 3, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 109, nameAr: 'الكافرون', nameEn: 'Al-Kafirun', nameEnTrans: 'The Disbelievers', ayahCount: 6, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 110, nameAr: 'النصر', nameEn: 'An-Nasr', nameEnTrans: 'The Divine Support', ayahCount: 3, juz: 30, revelation: RevelationType.medinan),
    SurahMeta(number: 111, nameAr: 'المسد', nameEn: 'Al-Masad', nameEnTrans: 'The Palm Fibre', ayahCount: 5, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 112, nameAr: 'الإخلاص', nameEn: 'Al-Ikhlas', nameEnTrans: 'The Sincerity', ayahCount: 4, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 113, nameAr: 'الفلق', nameEn: 'Al-Falaq', nameEnTrans: 'The Daybreak', ayahCount: 5, juz: 30, revelation: RevelationType.meccan),
    SurahMeta(number: 114, nameAr: 'الناس', nameEn: 'An-Nas', nameEnTrans: 'Mankind', ayahCount: 6, juz: 30, revelation: RevelationType.meccan),
  ];

  static SurahMeta bySurahNumber(int n) => all[n - 1];

  static List<SurahMeta> byJuz(int juz) =>
      all.where((s) => s.juz == juz).toList();
}

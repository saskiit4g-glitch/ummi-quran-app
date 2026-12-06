import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static final FlutterTts _tts = FlutterTts();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);

    await _tts.setLanguage('ar-SA');
    await _tts.setSpeechRate(0.45);
  }

  static Future<void> speakArabic(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  /// حساب مواقيت الصلاة لمدينة مكة المكرمة / جدة (توقيت أم القرى)
  static PrayerTimes getTodayPrayerTimes() {
    final coords = Coordinates(21.4858, 39.1925); // جدة / مكة
    final params = CalculationMethod.umm_al_qura.getParameters();
    final date = DateComponents.from(DateTime.now());
    return PrayerTimes(coords, date, params);
  }

  static Future<void> scheduleDailyPrayersAndAdhkar({
    required bool adhanEnabled,
    required bool randomAdhkarEnabled,
  }) async {
    await _plugin.cancelAll();

    if (adhanEnabled) {
      final prayers = getTodayPrayerTimes();
      final Map<int, MapEntry<String, DateTime>> list = {
        1: MapEntry('الفجر', prayers.fajr),
        2: MapEntry('الظهر', prayers.dhuhr),
        3: MapEntry('العصر', prayers.asr),
        4: MapEntry('المغرب', prayers.maghrib),
        5: MapEntry('العشاء', prayers.isha),
      };

      for (final entry in list.entries) {
        var time = entry.value.value;
        if (time.isBefore(DateTime.now())) {
          time = time.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          entry.key,
          'أذان ${entry.value.key} - مكة المكرمة',
          'حان الآن موعد صلاة ${entry.value.key}',
          tz.TZDateTime.from(time, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'adhan_channel',
              'تنبيهات الأذان',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    }

    if (randomAdhkarEnabled) {
      await _plugin.periodicallyShow(
        99,
        'اذكر الله يذكرك',
        'سبحان الله وبحمده، اللهم صل وسلم على نبينا محمد',
        RepeatInterval.hourly,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'adhkar_channel',
            'الأذكار التلقائية',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

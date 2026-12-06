import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/reciters_data.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  final String selectedReciterId;
  final ValueChanged<String> onReciterChanged;

  const SettingsScreen({
    super.key,
    required this.selectedReciterId,
    required this.onReciterChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _adhanEnabled = true;
  bool _randomAdhkarEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _adhanEnabled = prefs.getBool('adhan_enabled') ?? true;
        _randomAdhkarEnabled = prefs.getBool('random_adhkar') ?? true;
      });
    }
  }

  Future<void> _updateNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('adhan_enabled', _adhanEnabled);
    await prefs.setBool('random_adhkar', _randomAdhkarEnabled);
    await NotificationService.scheduleDailyPrayersAndAdhkar(
      adhanEnabled: _adhanEnabled,
      randomAdhkarEnabled: _randomAdhkarEnabled,
    );
  }

  String _fmt(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
    final prayers = NotificationService.getTodayPrayerTimes();
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مواقيت الصلاة اليوم (مكة / جدة)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF075E54)),
                ),
                const Divider(),
                _prayerRow('الفجر', _fmt(prayers.fajr)),
                _prayerRow('الظهر', _fmt(prayers.dhuhr)),
                _prayerRow('العصر', _fmt(prayers.asr)),
                _prayerRow('المغرب', _fmt(prayers.maghrib)),
                _prayerRow('العشاء', _fmt(prayers.isha)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          title: const Text('تفعيل أذان الحرم المكي تلقائياً', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          subtitle: const Text('إرسال تنبيه عند كل صلاة'),
          value: _adhanEnabled,
          activeColor: const Color(0xFF25D366),
          onChanged: (v) {
            setState(() => _adhanEnabled = v);
            _updateNotifications();
          },
        ),
        SwitchListTile(
          title: const Text('الأذكار الصوتية العشوائية', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          subtitle: const Text('تذكير كل ساعة بسبحان الله والصلاة على النبي'),
          value: _randomAdhkarEnabled,
          activeColor: const Color(0xFF25D366),
          onChanged: (v) {
            setState(() => _randomAdhkarEnabled = v);
            _updateNotifications();
          },
        ),
        const Divider(),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'القارئ الافتراضي:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF075E54)),
          ),
        ),
        for (final r in kReciters)
          RadioListTile<String>(
            title: Text(r.name, style: const TextStyle(fontSize: 17)),
            value: r.id,
            groupValue: widget.selectedReciterId,
            activeColor: const Color(0xFF25D366),
            onChanged: (val) {
              if (val != null) widget.onReciterChanged(val);
            },
          ),
      ],
    );
  }

  Widget _prayerRow(String name, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(time, style: const TextStyle(fontSize: 16, color: Color(0xFF075E54))),
        ],
      ),
    );
  }
}

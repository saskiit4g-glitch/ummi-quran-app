import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../data/reciters_data.dart';
import '../models/surah_info.dart';
import '../services/quran_api_service.dart';
import 'talqeen_call_screen.dart';

class SurahChatScreen extends StatefulWidget {
  final SurahInfo surah;
  final ReciterInfo initialReciter;

  const SurahChatScreen({
    super.key,
    required this.surah,
    required this.initialReciter,
  });

  @override
  State<SurahChatScreen> createState() => _SurahChatScreenState();
}

class _SurahChatScreenState extends State<SurahChatScreen> {
  final AudioPlayer _player = AudioPlayer();
  late ReciterInfo _selectedReciter;
  List<AyahAudio> _ayahs = [];
  bool _loading = true;
  bool _isPlaying = false;
  double _speed = 0.85; // سرعة هادئة مبدئياً

  @override
  void initState() {
    super.initState();
    _selectedReciter = widget.initialReciter;
    _loadSurah();
    _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
        });
      }
    });
  }

  Future<void> _loadSurah() async {
    setState(() => _loading = true);
    try {
      final ayahs = await QuranApiService.fetchSurahAyahs(
        widget.surah.number,
        _selectedReciter.alquranEdition,
      );
      if (mounted) {
        setState(() {
          _ayahs = ayahs;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _togglePlayFullSurah() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }
    final url = await QuranApiService.resolveFullSurahAudioUrl(
      widget.surah.number,
      _selectedReciter,
    );
    await _player.setUrl(url);
    await _player.setSpeed(_speed);
    await _player.play();
  }

  Future<void> _changeSpeed(double newSpeed) async {
    setState(() => _speed = newSpeed);
    await _player.setSpeed(newSpeed);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: widget.surah.color,
              child: Icon(widget.surah.icon, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سورة ${widget.surah.name}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  _selectedReciter.name,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'مكالمة التلقين (اسمع وردد)',
            icon: const Icon(Icons.call, size: 28),
            onPressed: _ayahs.isEmpty
                ? null
                : () {
                    _player.stop();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TalqeenCallScreen(
                          surah: widget.surah,
                          reciter: _selectedReciter,
                          ayahs: _ayahs,
                        ),
                      ),
                    );
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط اختيار الشيخ بضغطة واحدة
          Container(
            height: 56,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: kReciters.length,
              itemBuilder: (context, index) {
                final r = kReciters[index];
                final isSelected = r.id == _selectedReciter.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(r.name),
                    selected: isSelected,
                    selectedColor: const Color(0xFF25D366),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) {
                      _player.stop();
                      setState(() => _selectedReciter = r);
                      _loadSurah();
                    },
                  ),
                );
              },
            ),
          ),

          // قائمة الآيات كمحادثة واتساب
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _ayahs.length,
                    itemBuilder: (context, index) {
                      final ayah = _ayahs[index];
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCF8C6),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${ayah.text} ﴿${ayah.numberInSurah}﴾',
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiriQuran(
                                  fontSize: 23,
                                  height: 1.9,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    await _player.setUrl(ayah.audioUrl);
                                    await _player.setSpeed(_speed);
                                    await _player.play();
                                  },
                                  icon: const Icon(Icons.volume_up, color: Color(0xFF075E54)),
                                  label: const Text('استماع للآية'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // مشغل السورة الكامل مع التحكم بالسرعة
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('سرعة القارئ: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    for (final s in [0.5, 0.75, 1.0, 1.25])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text('${s}x'),
                          selected: _speed == s,
                          selectedColor: const Color(0xFF075E54),
                          labelStyle: TextStyle(
                            color: _speed == s ? Colors.white : Colors.black,
                          ),
                          onSelected: (_) => _changeSpeed(s),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onPressed: _togglePlayFullSurah,
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 30),
                    label: Text(
                      _isPlaying ? 'إيقاف التلاوة' : 'تشغيل السورة كاملة',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

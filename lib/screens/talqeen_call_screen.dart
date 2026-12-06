import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah_info.dart';
import '../services/quran_api_service.dart';

class TalqeenCallScreen extends StatefulWidget {
  final SurahInfo surah;
  final ReciterInfo reciter;
  final List<AyahAudio> ayahs;

  const TalqeenCallScreen({
    super.key,
    required this.surah,
    required this.reciter,
    required this.ayahs,
  });

  @override
  State<TalqeenCallScreen> createState() => _TalqeenCallScreenState();
}

class _TalqeenCallScreenState extends State<TalqeenCallScreen> {
  final AudioPlayer _player = AudioPlayer();
  int _currentIndex = 0;
  bool _hideText = false; // ميزة إخفاء النص للتسميع مثل تطبيق ترتيل
  String _status = 'اضغط استماع ليقرأ الشيخ الآية ببطء ثم ردد بعده';

  @override
  void initState() {
    super.initState();
    _playCurrentAyah();
  }

  Future<void> _playCurrentAyah() async {
    final ayah = widget.ayahs[_currentIndex];
    setState(() => _status = 'الشيخ يقرأ الآن...');
    await _player.setUrl(ayah.audioUrl);
    await _player.setSpeed(0.75); // بطيء ومناسب للتلقين
    await _player.play();
    if (mounted) {
      setState(() => _status = 'دورك الآن: ردد الآية بصوتك ثم اضغط التالي');
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ayah = widget.ayahs[_currentIndex];
    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const Text(
                    'مكالمة التلقين القرآني',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: widget.surah.color,
                    child: Icon(widget.surah.icon, color: Colors.white, size: 42),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'سورة ${widget.surah.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'الشيخ ${widget.reciter.name} • آية ${ayah.numberInSurah}',
                    style: const TextStyle(color: Color(0xFF25D366), fontSize: 16),
                  ),
                ],
              ),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      _hideText
                          ? '•••••• (النص مخفي للتسميع) ••••••'
                          : ayah.text,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.amiriQuran(
                        color: Colors.white,
                        fontSize: 24,
                        height: 1.9,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _status,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.amberAccent, fontSize: 15),
                    ),
                  ],
                ),
              ),

              Column(
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _hideText = !_hideText),
                    icon: Icon(
                      _hideText ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white70,
                    ),
                    label: Text(
                      _hideText ? 'إظهار الآية' : 'إخفاء الآية للتسميع',
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FloatingActionButton.large(
                        heroTag: 'repeat',
                        backgroundColor: Colors.blueGrey,
                        onPressed: _playCurrentAyah,
                        child: const Icon(Icons.replay, color: Colors.white, size: 34),
                      ),
                      FloatingActionButton.large(
                        heroTag: 'end',
                        backgroundColor: Colors.red,
                        onPressed: () => Navigator.pop(context),
                        child: const Icon(Icons.call_end, color: Colors.white, size: 34),
                      ),
                      FloatingActionButton.large(
                        heroTag: 'next',
                        backgroundColor: const Color(0xFF25D366),
                        onPressed: _currentIndex + 1 < widget.ayahs.length
                            ? () {
                                setState(() => _currentIndex++);
                                _playCurrentAyah();
                              }
                            : null,
                        child: const Icon(Icons.arrow_forward, color: Colors.white, size: 34),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../data/reciters_data.dart';
import '../data/surahs_data.dart';
import '../models/surah_info.dart';
import 'adhkar_qaida_screen.dart';
import 'settings_screen.dart';
import 'statuses_screen.dart';
import 'surah_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedReciterId = kReciters.first.id;
  String _searchQuery = '';

  ReciterInfo get _currentReciter =>
      kReciters.firstWhere((r) => r.id == _selectedReciterId, orElse: () => kReciters.first);

  @override
  Widget build(BuildContext context) {
    final filteredSurahs = kSurahs.where((s) {
      if (_searchQuery.isEmpty) return true;
      return s.name.contains(_searchQuery) || s.number.toString() == _searchQuery;
    }).toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF075E54),
          foregroundColor: Colors.white,
          title: const Text(
            'مصحف أمي وأذكارها',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
          ),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.chat), text: 'السور'),
              Tab(icon: Icon(Icons.amp_stories), text: 'الحالات'),
              Tab(icon: Icon(Icons.menu_book), text: 'الأذكار'),
              Tab(icon: Icon(Icons.settings), text: 'الأذان'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // تبويب 1: المحادثات (114 سورة)
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث برقم السورة أو اسمها...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v.trim()),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: filteredSurahs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final surah = filteredSurahs[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: surah.color,
                          child: Icon(surah.icon, color: Colors.white, size: 28),
                        ),
                        title: Text(
                          '${surah.number}. سورة ${surah.name}',
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${surah.hint} • ${surah.ayahCount} آية',
                          style: const TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        trailing: const Icon(Icons.volume_up, color: Color(0xFF25D366), size: 28),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahChatScreen(
                                surah: surah,
                                initialReciter: _currentReciter,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

            // تبويب 2: الحالات
            const StatusesScreen(),

            // تبويب 3: الأذكار والقاعدة النورانية
            const AdhkarQaidaScreen(),

            // تبويب 4: الأذان والإعدادات
            SettingsScreen(
              selectedReciterId: _selectedReciterId,
              onReciterChanged: (id) => setState(() => _selectedReciterId = id),
            ),
          ],
        ),
      ),
    );
  }
}

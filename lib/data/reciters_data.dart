import 'package:flutter/material.dart';
import '../models/surah_info.dart';

const List<ReciterInfo> kReciters = [
  ReciterInfo(
    id: 'alafasy',
    name: 'مشاري العفاسي',
    alquranEdition: 'ar.alafasy',
    mp3QuranSearchName: 'مشاري العفاسي',
    badgeColor: Color(0xFF075E54),
  ),
  ReciterInfo(
    id: 'sudais',
    name: 'عبد الرحمن السديس',
    alquranEdition: 'ar.abdurrahmaansudais',
    mp3QuranSearchName: 'عبدالرحمن السديس',
    badgeColor: Color(0xFF1B5E20),
  ),
  ReciterInfo(
    id: 'minshawi',
    name: 'محمد صديق المنشاوي',
    alquranEdition: 'ar.minshawi',
    mp3QuranSearchName: 'محمد صديق المنشاوي',
    badgeColor: Color(0xFF004D40),
  ),
  ReciterInfo(
    id: 'ayyub',
    name: 'محمد أيوب',
    alquranEdition: 'ar.muhammadayyoub',
    mp3QuranSearchName: 'محمد أيوب',
    badgeColor: Color(0xFF2E7D32),
  ),
  ReciterInfo(
    id: 'qarafi',
    name: 'د. عبد الله القرافي',
    alquranEdition: 'ar.alafasy', // احتياطي للآيات إذا لم تتوفر آية بآية
    mp3QuranSearchName: 'القرافي',
    badgeColor: Color(0xFF33691E),
  ),
  ReciterInfo(
    id: 'musa',
    name: 'عبد الله الموسى',
    alquranEdition: 'ar.alafasy',
    mp3QuranSearchName: 'عبدالله الموسى',
    badgeColor: Color(0xFF00695C),
  ),
  ReciterInfo(
    id: 'qazabri',
    name: 'عمر القزابري',
    alquranEdition: 'ar.alafasy',
    mp3QuranSearchName: 'عمر القزابري',
    badgeColor: Color(0xFF558B2F),
  ),
];

import 'package:flutter/material.dart';

class SurahInfo {
  final int number;
  final String name;
  final int ayahCount;
  final IconData icon;
  final Color color;
  final String hint;

  const SurahInfo({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.icon,
    required this.color,
    required this.hint,
  });
}

class ReciterInfo {
  final String id;
  final String name;
  final String alquranEdition;
  final String mp3QuranSearchName;
  final Color badgeColor;

  const ReciterInfo({
    required this.id,
    required this.name,
    required this.alquranEdition,
    required this.mp3QuranSearchName,
    required this.badgeColor,
  });
}

// Helper bersama untuk daftar genre, warna badge genre, ikon, dan format tanggal.
import 'package:flutter/material.dart';

const List<String> daftarGenreFilm = [
  'Action',
  'Drama',
  'Comedy',
  'Horror',
  'Sci-Fi',
];

const List<String> _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

// Mengembalikan warna khas untuk setiap genre film agar konsisten di semua halaman.
Color warnaGenre(String genre) {
  switch (genre) {
    case 'Action':
      return const Color(0xFFD32F2F);
    case 'Drama':
      return const Color(0xFF3949AB);
    case 'Comedy':
      return const Color(0xFFEF6C00);
    case 'Horror':
      return const Color(0xFF6A1B9A);
    case 'Sci-Fi':
      return const Color(0xFF00838F);
    default:
      return const Color(0xFF546E7A);
  }
}

// Mengembalikan ikon yang mewakili masing-masing genre film.
IconData ikonGenre(String genre) {
  switch (genre) {
    case 'Action':
      return Icons.local_fire_department_rounded;
    case 'Drama':
      return Icons.theater_comedy_rounded;
    case 'Comedy':
      return Icons.sentiment_very_satisfied_rounded;
    case 'Horror':
      return Icons.nights_stay_rounded;
    case 'Sci-Fi':
      return Icons.rocket_launch_rounded;
    default:
      return Icons.movie_rounded;
  }
}

// Memformat DateTime menjadi string ringkas seperti "14 Nov 2026".
String formatTanggal(DateTime tanggal) {
  final hari = tanggal.day.toString().padLeft(2, '0');
  final bulan = _namaBulan[tanggal.month - 1];
  return '$hari $bulan ${tanggal.year}';
}

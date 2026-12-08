// Kumpulan fungsi utilitas statistik untuk mengolah daftar film.
import '../models/film.dart';

// Menghitung rata-rata rating film dan membulatkan hasil ke 2 angka desimal.
double hitungRataRating(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 0.0;
  }

  double total = 0.0;
  for (final film in daftarFilm) {
    total += film.rating;
  }

  final rataRata = total / daftarFilm.length;
  return double.parse(rataRata.toStringAsFixed(2));
}

// Menentukan genre yang paling sering muncul menggunakan Map penghitung frekuensi.
String genreTerbanyak(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 'Belum ada';
  }

  final Map<String, int> jumlahPerGenre = {};
  for (final film in daftarFilm) {
    jumlahPerGenre[film.genre] = (jumlahPerGenre[film.genre] ?? 0) + 1;
  }

  String genreTop = daftarFilm.first.genre;
  int maksJumlah = 0;

  jumlahPerGenre.forEach((genre, jumlah) {
    if (jumlah > maksJumlah) {
      maksJumlah = jumlah;
      genreTop = genre;
    }
  });

  return genreTop;
}

// Menyaring film dengan rating >= minRating lalu mengurutkannya dari rating tertinggi.
List<Film> filterFavorit(List<Film> daftarFilm, double minRating) {
  final hasil = daftarFilm.where((film) => film.rating >= minRating).toList();
  hasil.sort((a, b) => b.rating.compareTo(a.rating));
  return hasil;
}

// Unit test untuk memastikan seluruh fungsi pada lib/utils/statistik.dart berjalan benar.
import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/utils/statistik.dart';

void main() {
  final sampleFilms = [
    Film(
      id: '1',
      judul: 'Interstellar',
      genre: 'Sci-Fi',
      rating: 9.5,
      tglTonton: DateTime(2026, 10, 12),
      catatan: 'Visual luar angkasa dan musiknya keren.',
    ),
    Film(
      id: '2',
      judul: 'John Wick',
      genre: 'Action',
      rating: 8.0,
      tglTonton: DateTime(2026, 10, 20),
      catatan: 'Koreografi aksi padat dari awal sampai akhir.',
    ),
    Film(
      id: '3',
      judul: 'Dune: Part Two',
      genre: 'Sci-Fi',
      rating: 9.0,
      tglTonton: DateTime(2026, 11, 2),
      catatan: 'Sinematografi dan scoring terasa megah.',
    ),
    Film(
      id: '4',
      judul: 'Agak Laen',
      genre: 'Comedy',
      rating: 7.5,
      tglTonton: DateTime(2026, 11, 15),
      catatan: 'Komedi segar, cocok ditonton bareng teman.',
    ),
    Film(
      id: '5',
      judul: 'The Conjuring',
      genre: 'Horror',
      rating: 6.5,
      tglTonton: DateTime(2026, 11, 18),
      catatan: 'Atmosfer horor klasik yang menegangkan.',
    ),
  ];

  group('hitungRataRating', () {
    test('mengembalikan 0.0 untuk list film kosong', () {
      expect(hitungRataRating([]), 0.0);
    });

    test('menghitung rata-rata dengan tepat dan membulatkan 2 desimal', () {
      final tigaFilm = [
        sampleFilms[0], // 9.5
        sampleFilms[1], // 8.0
        sampleFilms[4], // 6.5 -> rata-rata 8.0
      ];
      expect(hitungRataRating(tigaFilm), 8.0);

      final desimalPanjang = [
        Film(
          id: 'a',
          judul: 'Film A',
          genre: 'Drama',
          rating: 7.0,
          tglTonton: DateTime(2026, 11, 1),
          catatan: '-',
        ),
        Film(
          id: 'b',
          judul: 'Film B',
          genre: 'Drama',
          rating: 8.0,
          tglTonton: DateTime(2026, 11, 2),
          catatan: '-',
        ),
        Film(
          id: 'c',
          judul: 'Film C',
          genre: 'Drama',
          rating: 9.5,
          tglTonton: DateTime(2026, 11, 3),
          catatan: '-',
        ),
      ];
      // (7.0 + 8.0 + 9.5) / 3 = 8.16666... -> 8.17
      expect(hitungRataRating(desimalPanjang), 8.17);
    });
  });

  group('genreTerbanyak', () {
    test('mengembalikan "Belum ada" untuk list kosong', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test('mengembalikan genre yang paling banyak muncul', () {
      expect(genreTerbanyak(sampleFilms), 'Sci-Fi');
    });

    test('mengembalikan genre dengan benar jika hanya ada satu film', () {
      expect(genreTerbanyak([sampleFilms[3]]), 'Comedy');
    });
  });

  group('filterFavorit', () {
    test('menyaring film dengan rating >= minRating dan urut descending', () {
      final favorit = filterFavorit(sampleFilms, 8.0);
      expect(favorit.length, 3);
      expect(favorit.map((f) => f.judul).toList(), [
        'Interstellar',
        'Dune: Part Two',
        'John Wick',
      ]);
      expect(favorit[0].rating >= favorit[1].rating, isTrue);
      expect(favorit[1].rating >= favorit[2].rating, isTrue);
    });

    test(
      'mengembalikan list kosong jika tidak ada film mencapai minRating',
      () {
        final favorit = filterFavorit(sampleFilms, 9.8);
        expect(favorit, isEmpty);
      },
    );

    test(
      'menyertakan film dengan rating tepat sama dengan batas minRating',
      () {
        final favorit = filterFavorit(sampleFilms, 9.0);
        expect(favorit.length, 2);
        expect(favorit.last.rating, 9.0);
      },
    );
  });
}

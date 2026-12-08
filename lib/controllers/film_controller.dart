// Controller GetX utama untuk mengelola data film, filter, pencarian, pengurutan, tema, dan profil.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/film.dart';
import '../utils/statistik.dart';

class FilmController extends GetxController {
  var daftarFilm = <Film>[].obs;
  var filterGenre = ''.obs;
  var searchQuery = ''.obs;
  var sortBy = 'tanggal'.obs; // tanggal, rating, judul
  var sortAscending = false.obs;
  var isDarkMode = false.obs;
  var isLoading = false.obs;
  var tabIndex = 0.obs;

  // Data profil pengguna di tab Profil.
  var namaProfil = 'Dynasty Danna Gunawan'.obs;
  var nimProfil = '103082400037'.obs;
  var kelasProfil = 'IF-48-01'.obs;
  var emailProfil = 'dynastydanna@student.telkomuniversity.ac.id'.obs;

  @override
  void onInit() {
    super.onInit();
    _muatDataAwal();
  }

  // Mengisi data contoh awal melalui controller (tidak di-hardcode di UI).
  void _muatDataAwal() {
    daftarFilm.assignAll([
      Film(
        id: 'film-1',
        judul: 'Interstellar',
        genre: 'Sci-Fi',
        rating: 9.5,
        tglTonton: DateTime(2026, 11, 28),
        catatan:
            'Cerita perjalanan luar angkasa dan hubungan ayah-anak terasa sangat emosional. Scoring Hans Zimmer juara.',
      ),
      Film(
        id: 'film-2',
        judul: 'Dune: Part Two',
        genre: 'Sci-Fi',
        rating: 9.0,
        tglTonton: DateTime(2026, 11, 22),
        catatan:
            'Sinematografi gurun Arrakis megah sekali, alur politik dan aksinya jauh lebih intens dibanding bagian pertama.',
      ),
      Film(
        id: 'film-3',
        judul: 'The Batman',
        genre: 'Action',
        rating: 8.5,
        tglTonton: DateTime(2026, 11, 15),
        catatan:
            'Nuansa detektif noir Gotham terasa gelap dan realistis, adegan kejar-kejaran Batmobile sangat keren.',
      ),
      Film(
        id: 'film-4',
        judul: 'La La Land',
        genre: 'Drama',
        rating: 8.5,
        tglTonton: DateTime(2026, 11, 8),
        catatan:
            'Visual penuh warna, musiknya enak didengar ulang, dan ending-nya realistis sekaligus menyentuh.',
      ),
      Film(
        id: 'film-5',
        judul: 'Agak Laen',
        genre: 'Comedy',
        rating: 8.0,
        tglTonton: DateTime(2026, 10, 30),
        catatan:
            'Komedi lokal yang segar dari awal sampai akhir, chemistry keempat pemeran utamanya cocok banget.',
      ),
      Film(
        id: 'film-6',
        judul: 'Pengabdi Setan 2',
        genre: 'Horror',
        rating: 7.5,
        tglTonton: DateTime(2026, 10, 19),
        catatan:
            'Latar rumah susun tua bikin suasana makin mencekam, terutama adegan malam hari saat listrik padam.',
      ),
    ]);
  }

  // Menambahkan film baru ke daftar.
  void tambahFilm(Film film) {
    daftarFilm.insert(0, film);
  }

  // Memperbarui data film berdasarkan id.
  void updateFilm(Film filmBaru) {
    final index = daftarFilm.indexWhere((item) => item.id == filmBaru.id);
    if (index != -1) {
      daftarFilm[index] = filmBaru;
      daftarFilm.refresh();
    }
  }

  // Menghapus film dari daftar berdasarkan id.
  void hapusFilm(String id) {
    daftarFilm.removeWhere((item) => item.id == id);
  }

  // Menyimpan path foto hasil kamera sebagai poster film tertentu.
  void setPosterPath(String id, String path) {
    final index = daftarFilm.indexWhere((item) => item.id == id);
    if (index != -1) {
      daftarFilm[index].posterPath = path;
      daftarFilm.refresh();
    }
  }

  // Mengubah filter genre aktif; mengetuk genre yang sama akan mereset ke semua.
  void gantiFilter(String genre) {
    if (filterGenre.value == genre) {
      filterGenre.value = '';
    } else {
      filterGenre.value = genre;
    }
  }

  // Memperbarui kata kunci pencarian judul film secara reaktif.
  void gantiSearch(String query) {
    searchQuery.value = query;
  }

  // Mengatur kriteria dan arah pengurutan daftar film.
  void gantiSort(String kriteria) {
    if (sortBy.value == kriteria) {
      sortAscending.value = !sortAscending.value;
    } else {
      sortBy.value = kriteria;
      sortAscending.value = kriteria == 'judul';
    }
  }

  // Menyimpan aksi dengan indikator loading singkat agar transisi simpan terasa jelas.
  Future<void> jalankanDenganLoading(VoidCallback aksi) async {
    isLoading.value = true;
    await Future<void>.delayed(const Duration(milliseconds: 220));
    aksi();
    isLoading.value = false;
  }

  // Mengganti tema terang/gelap menggunakan GetX.
  void toggleDarkMode(bool aktif) {
    isDarkMode.value = aktif;
    Get.changeThemeMode(aktif ? ThemeMode.dark : ThemeMode.light);
  }

  // Menyimpan perubahan biodata profil.
  void simpanProfil({
    required String nama,
    required String nim,
    required String kelas,
    required String email,
  }) {
    namaProfil.value = nama;
    nimProfil.value = nim;
    kelasProfil.value = kelas;
    emailProfil.value = email;
  }

  // Mencari film berdasarkan id untuk halaman detail yang reaktif.
  Film? cariFilmById(String id) {
    for (final film in daftarFilm) {
      if (film.id == id) return film;
    }
    return null;
  }

  // Getter statistik reaktif menggunakan fungsi dari lib/utils/statistik.dart.
  int get totalFilm => daftarFilm.length;
  double get rataRating => hitungRataRating(daftarFilm);
  String get genreTop => genreTerbanyak(daftarFilm);
  List<Film> get filmFavorit => filterFavorit(daftarFilm, 8.0);

  // Mengambil maksimal 3 film terbaru berdasarkan tanggal tonton.
  List<Film> get filmTerbaru {
    final salinan = List<Film>.from(daftarFilm);
    salinan.sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return salinan.take(3).toList();
  }

  // Menghasilkan daftar film setelah melalui filter genre, pencarian, dan sorting.
  List<Film> get filmTersaring {
    final query = searchQuery.value.trim().toLowerCase();
    final genre = filterGenre.value;

    final hasil = daftarFilm.where((film) {
      final cocokGenre = genre.isEmpty || film.genre == genre;
      final cocokJudul =
          query.isEmpty || film.judul.toLowerCase().contains(query);
      return cocokGenre && cocokJudul;
    }).toList();

    hasil.sort((a, b) {
      int perbandingan;
      switch (sortBy.value) {
        case 'rating':
          perbandingan = a.rating.compareTo(b.rating);
          break;
        case 'judul':
          perbandingan = a.judul.toLowerCase().compareTo(b.judul.toLowerCase());
          break;
        case 'tanggal':
        default:
          perbandingan = a.tglTonton.compareTo(b.tglTonton);
          break;
      }
      return sortAscending.value ? perbandingan : -perbandingan;
    });

    return hasil;
  }
}

# MyMovieList

Aplikasi katalog film pribadi berbasis Flutter untuk mencatat film yang sudah maupun ingin ditonton, lengkap dengan statistik otomatis, manajemen state reaktif menggunakan GetX, dan pengambilan foto poster langsung dari kamera perangkat.

Project ini dikerjakan untuk memenuhi Ujian Tengah Semester (Take-Home Project) mata kuliah Pemrograman Perangkat Bergerak.

## Identitas Mahasiswa

| Keterangan | Detail |
| --- | --- |
| Nama | Dynasty Danna Gunawan |
| NIM | 103082400037 |
| Kelas | IF-48-01 |
| Mata Kuliah | Pemrograman Perangkat Bergerak (Semester Ganjil 2026/2027) |
| Institusi | Fakultas Informatika - Telkom University |

## Fitur Utama

- **Beranda & Statistik Reaktif**: Layout `Stack` dengan header gradient dan kartu statistik tumpang tindih (Total Film, Rata-rata Rating, Genre Terbanyak), daftar horizontal maksimal 3 film terbaru, serta ringkasan film favorit (rating >= 8.0).
- **Navigasi 3 Tab (`IndexedStack`)**: Perpindahan antar tab Beranda, Daftar Film, dan Profil tanpa kehilangan state tiap halaman.
- **CRUD Film Lengkap**:
  - **Tambah Film**: Tekan FAB di Daftar Film -> muncul Snackbar `"Mau tambah film?"` dengan aksi `"TAMBAH"` -> membuka Dialog Form berisi Judul (validasi minimal 2 karakter), Dropdown Genre (5 pilihan), Slider Rating (0.0 - 10.0 step 0.5), DatePicker Tanggal Tonton, dan Catatan.
  - **Detail Film (`onTap`)**: Menampilkan poster atau placeholder berwarna sesuai genre, judul besar, chip genre, rating bintang, tanggal tonton, dan catatan di dalam `Card`.
  - **Edit Film (`onLongPress`)**: Membuka halaman form yang sudah terisi data film terpilih beserta tombol `BATAL` dan `PERBARUI`.
  - **Hapus Film (`onDoubleTap`)**: Menampilkan dialog konfirmasi `"Hapus film [judul]?"` beserta notifikasi `Get.snackbar`.
- **State Management & Navigasi GetX**: Menggunakan `GetMaterialApp`, `FilmController extends GetxController`, `Obx` untuk pembaruan UI reaktif, `Get.put`/`Get.find`, navigasi penuh `Get.to()` & `Get.back()`, dan notifikasi `Get.snackbar` berwarna berbeda untuk setiap aksi.
- **Integrasi Kamera (`KameraFilmPage`)**: Preview kamera belakang sebagai default, tombol ganti kamera depan/belakang tanpa restart aplikasi, capture foto dengan thumbnail `60x60` di pojok kanan atas, `ModalBottomSheet` preview full-size dengan tombol `Close` dan `"Gunakan Foto Ini"`.
- **Unit Test & Widget Test**: Pengujian fungsi statistik (`hitungRataRating`, `genreTerbanyak`, `filterFavorit`) pada `test/statistik_test.dart` serta pengujian tampilan responsif `360x640` pada `test/app_ui_test.dart`.

### Fitur Tambahan (Bonus)

- **Hero Animation**: Transisi poster dari daftar film ke halaman Detail.
- **Search Bar Reaktif**: Pencarian film berdasarkan judul secara real-time.
- **Dark Mode Toggle**: Switch tema terang/gelap di tab Profil dengan `Get.changeThemeMode`.
- **Sort Option**: Pengurutan daftar film berdasarkan Tanggal, Rating, atau Judul (ascending/descending).
- **Loading & Empty State**: Indikator loading saat menyimpan data dan tampilan ilustrasi khusus saat daftar/hasil pencarian kosong.

## Screenshot Aplikasi

| Beranda | Daftar Film | Dialog Tambah Film |
| :---: | :---: | :---: |
| ![Beranda](docs/screenshots/01_beranda.png) | ![Daftar Film](docs/screenshots/02_daftar_film.png) | ![Dialog Tambah Film](docs/screenshots/03_dialog_tambah_film.png) |

| Detail Film | Edit Film | Profil | Mode Gelap & Filter |
| :---: | :---: | :---: | :---: |
| ![Detail Film](docs/screenshots/04_detail_film.png) | ![Edit Film](docs/screenshots/05_edit_film.png) | ![Profil](docs/screenshots/06_profil.png) | ![Mode Gelap](docs/screenshots/07_dark_mode_filter.png) |

## Tech Stack

- **Flutter** `3.47.7` (Material 3)
- **Dart SDK** `^3.13.5`
- **GetX** (`get: ^4.7.3`) - State management, dependency injection, routing, dan snackbar
- **Camera** (`camera: ^0.12.2`) - Preview kamera, switch kamera, dan pengambilan foto poster
- **Flutter Test** (`flutter_test`) - Unit testing dan widget testing

## Struktur Folder

```text
lib/
├── main.dart
├── models/
│   └── film.dart
├── controllers/
│   └── film_controller.dart
├── pages/
│   ├── home_page.dart
│   ├── beranda_page.dart
│   ├── film_list_page.dart
│   ├── profil_page.dart
│   ├── film_detail_page.dart
│   ├── film_edit_page.dart
│   └── kamera_page.dart
├── utils/
│   ├── statistik.dart
│   └── film_helper.dart
└── widgets/
    ├── kartu_film.dart
    └── chip_filter.dart
test/
├── statistik_test.dart
└── app_ui_test.dart
docs/
└── screenshots/
```

## Cara Menjalankan Project

1. Clone repository ini:
   ```bash
   git clone https://github.com/dynastygunawan22/-mymovielist-103082400037.git
   cd -mymovielist-103082400037
   ```
2. Pasang seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan analisis kode dan unit test:
   ```bash
   flutter analyze
   flutter test
   ```
4. Jalankan aplikasi di emulator Android atau perangkat fisik:
   ```bash
   flutter run
   ```

> **Catatan Kamera**: Fitur kamera (`camera`) berjalan penuh pada perangkat Android fisik atau emulator Android dengan kamera virtual aktif (`minSdkVersion` sudah diatur ke 21 dan izin `android.permission.CAMERA` telah ditambahkan pada `AndroidManifest.xml`).

## Referensi & Credit

- [Dokumentasi Resmi Flutter](https://docs.flutter.dev/) - Layout (`Stack`, `IndexedStack`, `ListView`), Form, Material 3, dan Testing.
- [Dokumentasi Resmi Dart](https://dart.dev/guides) - Pengolahan `List`, `Map`, dan null-safety.
- [Package GetX di pub.dev](https://pub.dev/packages/get) - Penggunaan `GetxController`, `Obx`, `Get.put`/`Get.find`, `Get.to`/`Get.back`, `Get.snackbar`, dan `Get.changeThemeMode`.
- [Package Camera di pub.dev](https://pub.dev/packages/camera) - Inisialisasi `CameraController`, pergantian kamera depan/belakang, dan `takePicture`.
- Modul Praktikum Pemrograman Perangkat Bergerak (Modul 3 - 10), Laboratorium Praktikum Informatika, Fakultas Informatika - Telkom University.

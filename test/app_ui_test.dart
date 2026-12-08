// Widget test untuk memastikan tampilan responsif di layar 360x640 dan alur CRUD/GetX utama berjalan tanpa overflow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/main.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put(FilmController());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'Seluruh tab dan navigasi tampil tanpa overflow di layar 360x640',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyMovieListApp());
      await tester.pumpAndSettle();

      // Tab Beranda tampil dengan statistik reaktif
      expect(find.text('MyMovieList'), findsOneWidget);
      expect(find.text('Total Film'), findsOneWidget);
      expect(find.text('Rata Rating'), findsOneWidget);
      expect(find.text('Genre Top'), findsOneWidget);
      expect(find.text('Film Terbaru'), findsOneWidget);

      // Pindah ke Tab Daftar Film
      await tester.tap(find.text('Daftar Film'));
      await tester.pumpAndSettle();
      expect(find.text('Interstellar'), findsWidgets);

      // Uji filter chip genre reaktif (Action -> 1 kartu film: The Batman)
      await tester.tap(find.widgetWithText(ChoiceChip, 'Action'));
      await tester.pumpAndSettle();
      final controller = Get.find<FilmController>();
      expect(controller.filmTersaring.length, 1);
      expect(controller.filmTersaring.first.judul, 'The Batman');

      // Reset filter ke Semua
      await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
      await tester.pumpAndSettle();
      expect(controller.filmTersaring.length, 6);

      // Uji FAB -> Snackbar "Mau tambah film?" -> Action "TAMBAH" -> Dialog Form
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Mau tambah film?'), findsOneWidget);
      expect(find.text('TAMBAH'), findsOneWidget);

      await tester.tap(find.text('TAMBAH'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Film Baru'), findsOneWidget);

      // Uji validasi judul kosong menampilkan error inline
      await tester.tap(find.text('SIMPAN'));
      await tester.pumpAndSettle();
      expect(find.text('Judul wajib diisi minimal 2 karakter'), findsOneWidget);

      // Tutup dialog dengan BATAL
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Film Baru'), findsNothing);

      // Tap item film pertama di Daftar Film membuka halaman Detail
      // (tunggu double-tap timeout karena KartuFilm juga mendukung onDoubleTap)
      await tester.tap(find.text('Interstellar').hitTestable().first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Detail Film'), findsOneWidget);
      expect(find.text('Foto Poster'), findsOneWidget);

      // Buka halaman Edit dari tombol edit
      await tester.tap(find.byTooltip('Edit Film'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Film'), findsOneWidget);
      expect(find.text('PERBARUI'), findsOneWidget);

      // Kembali ke Detail lalu Daftar Film
      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();
      Get.back();
      await tester.pumpAndSettle();

      // Pindah ke Tab Profil dan uji 4 TextField + Switch Mode Gelap
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Biodata Pemilik Katalog'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);
    },
  );
}

// Halaman Detail Film menampilkan poster, judul besar, chip genre, rating bintang, tanggal, catatan, dan FAB kamera.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/film_helper.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_edit_page.dart';
import 'kamera_page.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  // Membangun tampilan 5 bintang berdasarkan skala rating 0.0 - 10.0.
  Widget _buildBintang(double rating) {
    final skalaLima = rating / 2.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final posisi = index + 1;
        IconData ikon;
        if (skalaLima >= posisi) {
          ikon = Icons.star_rounded;
        } else if (skalaLima >= posisi - 0.5) {
          ikon = Icons.star_half_rounded;
        } else {
          ikon = Icons.star_outline_rounded;
        }
        return Icon(ikon, color: Colors.amber.shade600, size: 22);
      }),
    );
  }

  void _konfirmasiHapus(FilmController c, Film film) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.deepOrange.shade700,
            ),
            onPressed: () {
              c.hapusFilm(film.id);
              Get.back();
              Get.back();
              Get.snackbar(
                'Film Dihapus',
                'Film "${film.judul}" berhasil dihapus.',
                backgroundColor: Colors.deepOrange.shade700,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(12),
              );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);

    return Obx(() {
      final film = c.cariFilmById(filmId);
      if (film == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Film')),
          body: const Center(child: Text('Data film tidak ditemukan.')),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Detail Film',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: 'Edit Film',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Get.to(() => FilmEditPage(film: film)),
            ),
            IconButton(
              tooltip: 'Hapus Film',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _konfirmasiHapus(c, film),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster atau placeholder dengan animasi Hero dari daftar film
              PosterFilm(
                film: film,
                width: double.infinity,
                height: 250,
                borderRadius: 18,
                pakaiHero: true,
              ),
              const SizedBox(height: 18),

              // Judul besar film
              Text(
                film.judul,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),

              // Chip genre berwarna + tanggal tonton
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BadgeGenre(genre: film.genre, besar: true),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Ditonton ${formatTanggal(film.tglTonton)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Kartu rating bintang
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _buildBintang(film.rating),
                      const Spacer(),
                      Text(
                        '${film.rating.toStringAsFixed(1)} / 10.0',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Kartu catatan pribadi
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notes_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Catatan Tontonan',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          film.catatan.isEmpty
                              ? 'Belum ada catatan untuk film ini.'
                              : film.catatan,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.to(() => KameraFilmPage(filmId: film.id)),
          icon: const Icon(Icons.camera_alt_rounded),
          label: const Text('Foto Poster'),
        ),
      );
    });
  }
}

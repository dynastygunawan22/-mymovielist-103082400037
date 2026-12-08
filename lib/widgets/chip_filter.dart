// Widget reusable untuk chip filter genre reaktif (Obx) dan badge genre berwarna.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../utils/film_helper.dart';

// Baris chip filter genre yang otomatis memperbarui ListView melalui GetX Obx.
class ChipFilterGenre extends StatelessWidget {
  const ChipFilterGenre({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);
    final opsi = ['', ...daftarGenreFilm];

    return SizedBox(
      height: 40,
      child: Obx(() {
        final aktif = c.filterGenre.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: opsi.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final genre = opsi[index];
            final label = genre.isEmpty ? 'Semua' : genre;
            final terpilih = aktif == genre;
            final warnaAktif = genre.isEmpty
                ? theme.colorScheme.primary
                : warnaGenre(genre);

            return ChoiceChip(
              label: Text(label),
              selected: terpilih,
              showCheckmark: false,
              selectedColor: warnaAktif,
              backgroundColor: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.6),
              side: BorderSide(
                color: terpilih
                    ? warnaAktif
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
              ),
              labelStyle: TextStyle(
                color: terpilih ? Colors.white : theme.colorScheme.onSurface,
                fontWeight: terpilih ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
              onSelected: (_) {
                if (genre.isEmpty) {
                  c.filterGenre.value = '';
                } else {
                  c.gantiFilter(genre);
                }
              },
            );
          },
        );
      }),
    );
  }
}

// Badge kecil berwarna untuk menampilkan label genre di kartu maupun halaman detail.
class BadgeGenre extends StatelessWidget {
  final String genre;
  final bool besar;

  const BadgeGenre({super.key, required this.genre, this.besar = false});

  @override
  Widget build(BuildContext context) {
    final warna = warnaGenre(genre);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: besar ? 12 : 8,
        vertical: besar ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikonGenre(genre), size: besar ? 15 : 12, color: warna),
          const SizedBox(width: 4),
          Text(
            genre,
            style: TextStyle(
              color: warna,
              fontWeight: FontWeight.w600,
              fontSize: besar ? 13 : 11,
            ),
          ),
        ],
      ),
    );
  }
}

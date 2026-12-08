// Tab Beranda dengan layout Stack header gradient, kartu statistik tumpang tindih, dan ListView horizontal film terbaru.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/film_helper.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header gradient + Card statistik tumpang tindih memakai Stack
          SizedBox(
            height: 248,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 190,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF151C48), Color(0xFF283593)]
                          : const [Color(0xFF1A237E), Color(0xFF3949AB)],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Obx(
                              () => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'MyMovieList',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Halo, ${c.namaProfil.value}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.local_movies_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Card statistik tumpang tindih di atas batas bawah header gradient
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 0,
                  child: Card(
                    elevation: 4,
                    shadowColor: Colors.black.withValues(alpha: 0.16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      child: Obx(
                        () => Row(
                          children: [
                            Expanded(
                              child: _ItemStatistik(
                                ikon: Icons.video_library_rounded,
                                warna: const Color(0xFF3949AB),
                                nilai: '${c.totalFilm}',
                                label: 'Total Film',
                              ),
                            ),
                            _PembatasVertikal(),
                            Expanded(
                              child: _ItemStatistik(
                                ikon: Icons.star_rounded,
                                warna: Colors.amber.shade700,
                                nilai: c.rataRating.toStringAsFixed(2),
                                label: 'Rata Rating',
                              ),
                            ),
                            _PembatasVertikal(),
                            Expanded(
                              child: _ItemStatistik(
                                ikon: Icons.category_rounded,
                                warna: Colors.teal.shade600,
                                nilai: c.genreTop,
                                label: 'Genre Top',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Bagian 3 film terbaru (ListView horizontal)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Film Terbaru',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => c.tabIndex.value = 1,
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 232,
            child: Obx(() {
              final terbaru = c.filmTerbaru;
              if (terbaru.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.movie_creation_outlined,
                            size: 38,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 8),
                          const Text('Belum ada film tercatat.'),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: terbaru.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final film = terbaru[index];
                  return _KartuFilmHorizontal(
                    film: film,
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                  );
                },
              );
            }),
          ),

          const SizedBox(height: 22),

          // Bagian ringkasan film favorit (rating >= 8.0) memakai filterFavorit
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Rekomendasi Favorit (Rating >= 8.0)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final favorit = c.filmFavorit;
            if (favorit.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Belum ada film dengan rating minimal 8.0.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: favorit.take(3).map((film) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () =>
                          Get.to(() => FilmDetailPage(filmId: film.id)),
                      leading: PosterFilm(
                        film: film,
                        width: 44,
                        height: 58,
                        borderRadius: 8,
                        pakaiHero: false,
                      ),
                      title: Text(
                        film.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${film.genre} • ${formatTanggal(film.tglTonton)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 18,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            film.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ItemStatistik extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String nilai;
  final String label;

  const _ItemStatistik({
    required this.ikon,
    required this.warna,
    required this.nilai,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, color: warna, size: 22),
        const SizedBox(height: 6),
        Text(
          nilai,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PembatasVertikal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
    );
  }
}

class _KartuFilmHorizontal extends StatelessWidget {
  final Film film;
  final VoidCallback onTap;

  const _KartuFilmHorizontal({required this.film, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PosterFilm(
                film: film,
                width: 156,
                height: 122,
                borderRadius: 0,
                pakaiHero: false,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        film.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      BadgeGenre(genre: film.genre),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            film.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              formatTanggal(film.tglTonton),
                              maxLines: 1,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

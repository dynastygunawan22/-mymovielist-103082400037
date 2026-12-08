// Tab Daftar Film berisi pencarian reaktif, chip filter genre, opsi sort, ListView film, dan FAB tambah film.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/film_helper.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key});

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Menampilkan Snackbar konfirmasi dengan action TAMBAH saat FAB ditekan.
  void _tampilkanSnackbarTambah() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Mau tambah film?'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'TAMBAH',
            onPressed: _bukaDialogTambahFilm,
          ),
        ),
      );
  }

  void _bukaDialogTambahFilm() {
    Get.dialog(const _DialogTambahFilm(), barrierDismissible: false);
  }

  // Dialog konfirmasi saat item film di-double-tap untuk dihapus.
  void _konfirmasiHapus(Film film) {
    final c = Get.find<FilmController>();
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
              Get.snackbar(
                'Film Dihapus',
                'Film "${film.judul}" berhasil dihapus dari daftar.',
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Film',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${c.filmTersaring.length} film',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar reaktif untuk filter judul film saat mengetik
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Obx(
              () => TextField(
                controller: _searchCtrl,
                onChanged: c.gantiSearch,
                decoration: InputDecoration(
                  hintText: 'Cari judul film...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: c.searchQuery.value.isNotEmpty
                      ? IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            c.gantiSearch('');
                          },
                        )
                      : null,
                  filled: true,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // Chip filter genre reaktif
          const ChipFilterGenre(),

          // Bar opsi sort (Tanggal, Rating, Judul + asc/desc)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Obx(
              () => Row(
                children: [
                  Text(
                    'Urut:',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _ChipSort(
                            label: 'Tanggal',
                            kriteria: 'tanggal',
                            aktif: c.sortBy.value == 'tanggal',
                            ascending: c.sortAscending.value,
                            onTap: () => c.gantiSort('tanggal'),
                          ),
                          const SizedBox(width: 6),
                          _ChipSort(
                            label: 'Rating',
                            kriteria: 'rating',
                            aktif: c.sortBy.value == 'rating',
                            ascending: c.sortAscending.value,
                            onTap: () => c.gantiSort('rating'),
                          ),
                          const SizedBox(width: 6),
                          _ChipSort(
                            label: 'Judul',
                            kriteria: 'judul',
                            aktif: c.sortBy.value == 'judul',
                            ascending: c.sortAscending.value,
                            onTap: () => c.gantiSort('judul'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Petunjuk singkat interaksi item daftar film
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tap: Detail  •  Tahan: Edit  •  Ketuk 2x: Hapus',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),

          // Indikator loading saat proses simpan
          Obx(
            () => c.isLoading.value
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ListView vertikal daftar film
          Expanded(
            child: Obx(() {
              final daftar = c.filmTersaring;
              if (daftar.isEmpty) {
                final sedangFilter =
                    c.filterGenre.value.isNotEmpty ||
                    c.searchQuery.value.trim().isNotEmpty;
                return _EmptyStateFilm(
                  sedangFilter: sedangFilter,
                  onResetFilter: () {
                    _searchCtrl.clear();
                    c.gantiSearch('');
                    c.filterGenre.value = '';
                  },
                  onTambahFilm: _bukaDialogTambahFilm,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                itemCount: daftar.length,
                itemBuilder: (context, index) {
                  final film = daftar[index];
                  return KartuFilm(
                    film: film,
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                    onLongPress: () => Get.to(() => FilmEditPage(film: film)),
                    onDoubleTap: () => _konfirmasiHapus(film),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tampilkanSnackbarTambah,
        tooltip: 'Tambah Film',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _ChipSort extends StatelessWidget {
  final String label;
  final String kriteria;
  final bool aktif;
  final bool ascending;
  final VoidCallback onTap;

  const _ChipSort({
    required this.label,
    required this.kriteria,
    required this.aktif,
    required this.ascending,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ActionChip(
      visualDensity: VisualDensity.compact,
      avatar: aktif
          ? Icon(
              ascending
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 14,
              color: theme.colorScheme.primary,
            )
          : null,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
          color: aktif
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
      side: BorderSide(
        color: aktif
            ? theme.colorScheme.primary.withValues(alpha: 0.6)
            : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
      ),
      onPressed: onTap,
    );
  }
}

// Empty state bergambar saat daftar film kosong atau hasil pencarian tidak ditemukan.
class _EmptyStateFilm extends StatelessWidget {
  final bool sedangFilter;
  final VoidCallback onResetFilter;
  final VoidCallback onTambahFilm;

  const _EmptyStateFilm({
    required this.sedangFilter,
    required this.onResetFilter,
    required this.onTambahFilm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primaryContainer.withValues(
                      alpha: 0.55,
                    ),
                  ),
                ),
                Icon(
                  sedangFilter
                      ? Icons.search_off_rounded
                      : Icons.theaters_rounded,
                  size: 52,
                  color: theme.colorScheme.primary,
                ),
                Positioned(
                  right: 12,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade600,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              sedangFilter
                  ? 'Film tidak ditemukan'
                  : 'Daftar film masih kosong',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sedangFilter
                  ? 'Coba ubah kata kunci pencarian atau pilih genre lain.'
                  : 'Mulai catat film yang sudah kamu tonton atau ingin kamu tonton.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            sedangFilter
                ? OutlinedButton.icon(
                    onPressed: onResetFilter,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset Filter'),
                  )
                : FilledButton.icon(
                    onPressed: onTambahFilm,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Tambah Film Pertama'),
                  ),
          ],
        ),
      ),
    );
  }
}

// Dialog form tambah film dengan lifecycle TextEditingController yang rapi.
class _DialogTambahFilm extends StatefulWidget {
  const _DialogTambahFilm();

  @override
  State<_DialogTambahFilm> createState() => _DialogTambahFilmState();
}

class _DialogTambahFilmState extends State<_DialogTambahFilm> {
  final TextEditingController _judulCtrl = TextEditingController();
  final TextEditingController _catatanCtrl = TextEditingController();

  final RxString _genreDipilih = daftarGenreFilm.first.obs;
  final RxDouble _ratingDipilih = 8.0.obs;
  final Rx<DateTime> _tglTonton = DateTime.now().obs;
  final RxnString _errorJudul = RxnString();
  final RxBool _sedangSimpan = false.obs;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final terpilih = await showDatePicker(
      context: context,
      initialDate: _tglTonton.value,
      firstDate: DateTime(1990),
      lastDate: DateTime(2035),
    );
    if (terpilih != null) {
      _tglTonton.value = terpilih;
    }
  }

  Future<void> _simpanFilm() async {
    final judul = _judulCtrl.text.trim();
    if (judul.length < 2) {
      _errorJudul.value = 'Judul wajib diisi minimal 2 karakter';
      Get.snackbar(
        'Validasi Gagal',
        'Judul film wajib diisi minimal 2 karakter.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    _errorJudul.value = null;
    _sedangSimpan.value = true;

    final c = Get.find<FilmController>();
    final filmBaru = Film(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: judul,
      genre: _genreDipilih.value,
      rating: _ratingDipilih.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanCtrl.text.trim(),
    );

    await c.jalankanDenganLoading(() {
      c.tambahFilm(filmBaru);
    });

    _sedangSimpan.value = false;
    Get.back(closeOverlays: true);
    Get.snackbar(
      'Berhasil Ditambahkan',
      'Film "${filmBaru.judul}" berhasil masuk ke daftar.',
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      title: const Text(
        'Tambah Film Baru',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TextField Judul + validasi inline di bawah TextField
              Obx(
                () => TextField(
                  controller: _judulCtrl,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (val) {
                    if (_errorJudul.value != null && val.trim().length >= 2) {
                      _errorJudul.value = null;
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Judul Film',
                    hintText: 'Contoh: Inception',
                    prefixIcon: const Icon(Icons.movie_outlined),
                    errorText: _errorJudul.value,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. Dropdown Genre (5 pilihan)
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: _genreDipilih.value,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Genre',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: daftarGenreFilm
                      .map(
                        (genre) => DropdownMenuItem<String>(
                          value: genre,
                          child: Text(genre),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      _genreDipilih.value = val;
                    }
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 3. Slider Rating (0.0 - 10.0, step 0.5, divisions 20)
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Rating',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_ratingDipilih.value.toStringAsFixed(1)}/10',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    Slider(
                      value: _ratingDipilih.value,
                      min: 0.0,
                      max: 10.0,
                      divisions: 20,
                      label: _ratingDipilih.value.toStringAsFixed(1),
                      onChanged: (val) => _ratingDipilih.value = val,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // 4. DatePicker Tanggal Tonton (default hari ini)
              Obx(
                () => InkWell(
                  onTap: _pilihTanggal,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Tonton',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatTanggal(_tglTonton.value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.edit_calendar_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 5. TextField Catatan (maxLines 3)
              TextField(
                controller: _catatanCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: 'Tulis kesan singkat tentang film ini...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: _sedangSimpan.value
                ? null
                : () => Get.back(closeOverlays: true),
            child: const Text('BATAL'),
          ),
        ),
        Obx(
          () => FilledButton(
            onPressed: _sedangSimpan.value ? null : _simpanFilm,
            child: _sedangSimpan.value
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('SIMPAN'),
          ),
        ),
      ],
    );
  }
}

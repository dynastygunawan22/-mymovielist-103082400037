// Halaman Edit Film dengan form pre-filled dari data film terpilih, tombol BATAL dan PERBARUI.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../utils/film_helper.dart';

class FilmEditPage extends StatefulWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  late final TextEditingController _judulCtrl;
  late final TextEditingController _catatanCtrl;
  late final RxString _genreDipilih;
  late final RxDouble _ratingDipilih;
  late final Rx<DateTime> _tglTonton;

  final RxnString _errorJudul = RxnString();
  final RxBool _sedangSimpan = false.obs;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.film.judul);
    _catatanCtrl = TextEditingController(text: widget.film.catatan);
    _genreDipilih = widget.film.genre.obs;
    _ratingDipilih = widget.film.rating.obs;
    _tglTonton = widget.film.tglTonton.obs;
  }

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

  Future<void> _perbaruiFilm() async {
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
    final filmDiperbarui = widget.film.copyWith(
      judul: judul,
      genre: _genreDipilih.value,
      rating: _ratingDipilih.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanCtrl.text.trim(),
    );

    await c.jalankanDenganLoading(() {
      c.updateFilm(filmDiperbarui);
    });

    _sedangSimpan.value = false;
    Get.back(closeOverlays: true);
    Get.snackbar(
      'Film Diperbarui',
      'Perubahan pada "${filmDiperbarui.judul}" berhasil disimpan.',
      backgroundColor: Colors.blue.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Film',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                      prefixIcon: const Icon(Icons.movie_outlined),
                      errorText: _errorJudul.value,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Obx(
                  () => DropdownButtonFormField<String>(
                    initialValue: _genreDipilih.value,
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
                const SizedBox(height: 16),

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
                const SizedBox(height: 8),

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
                const SizedBox(height: 16),

                TextField(
                  controller: _catatanCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 22),

                Obx(
                  () => Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _sedangSimpan.value
                              ? null
                              : () => Get.back(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('BATAL'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _sedangSimpan.value ? null : _perbaruiFilm,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: _sedangSimpan.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('PERBARUI'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

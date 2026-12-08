// Tab Profil berisi form biodata mahasiswa (4 TextField dengan prefix icon + tombol Simpan) serta toggle dark mode GetX.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _kelasCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final c = Get.find<FilmController>();
    _namaCtrl = TextEditingController(text: c.namaProfil.value);
    _nimCtrl = TextEditingController(text: c.nimProfil.value);
    _kelasCtrl = TextEditingController(text: c.kelasProfil.value);
    _emailCtrl = TextEditingController(text: c.emailProfil.value);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _kelasCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _simpanBiodata() {
    final nama = _namaCtrl.text.trim();
    final nim = _nimCtrl.text.trim();
    final kelas = _kelasCtrl.text.trim();
    final email = _emailCtrl.text.trim();

    if (nama.isEmpty || nim.isEmpty) {
      Get.snackbar(
        'Validasi Profil',
        'Nama Lengkap dan NIM tidak boleh kosong.',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    final c = Get.find<FilmController>();
    c.simpanProfil(nama: nama, nim: nim, kelas: kelas, email: email);

    Get.snackbar(
      'Profil Tersimpan',
      'Data biodata $nama berhasil disimpan.',
      backgroundColor: Colors.indigo.shade700,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  String _ambilInisial(String nama) {
    final bagian = nama.trim().split(RegExp(r'\s+'));
    if (bagian.isEmpty || bagian.first.isEmpty) return 'ML';
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return '${bagian[0][0]}${bagian[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FilmController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kartu ringkasan identitas reaktif
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Obx(
                  () => Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          _ambilInisial(c.namaProfil.value),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.namaProfil.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${c.nimProfil.value} • ${c.kelasProfil.value}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${c.totalFilm} film tercatat • Rata rating ${c.rataRating.toStringAsFixed(2)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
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
            const SizedBox(height: 12),

            // Toggle tema terang / gelap memakai GetX
            Card(
              elevation: 1,
              child: Obx(
                () => SwitchListTile(
                  secondary: Icon(
                    c.isDarkMode.value
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Mode Gelap',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    c.isDarkMode.value
                        ? 'Tampilan gelap aktif'
                        : 'Tampilan terang aktif',
                  ),
                  value: c.isDarkMode.value,
                  onChanged: c.toggleDarkMode,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Form biodata 4 TextField dengan icon prefix + tombol Simpan
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Biodata Pemilik Katalog',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _namaCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nimCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'NIM',
                        prefixIcon: Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _kelasCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Kelas',
                        prefixIcon: Icon(Icons.class_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _simpanBiodata,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Simpan'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

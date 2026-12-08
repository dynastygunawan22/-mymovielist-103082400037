// Halaman kamera untuk mengambil foto poster film, ganti kamera depan/belakang, preview thumbnail 60x60, dan simpan ke FilmController.
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage> {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;

  int _selectedCameraIndex = 0;
  XFile? _capturedImage;

  bool _isCameraReady = false;
  bool _isTakingPicture = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  // Mencari kamera yang tersedia dan memilih kamera belakang sebagai default.
  Future<void> _initCamera() async {
    setState(() {
      _errorMessage = null;
      _isCameraReady = false;
    });

    try {
      _cameras = await availableCameras();
      if (!mounted) return;

      if (_cameras.isEmpty) {
        setState(() {
          _errorMessage = 'Kamera tidak ditemukan pada perangkat ini.';
        });
        return;
      }

      final backIndex = _cameras.indexWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIndex != -1 ? backIndex : 0;

      await _startCamera(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal mengakses kamera: $e';
      });
    }
  }

  // Menginisialisasi CameraController untuk kamera yang dipilih.
  Future<void> _startCamera(CameraDescription camera) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _isCameraReady = true;
        _errorMessage = null;
      });
    } catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _isCameraReady = false;
        _controller = null;
        _errorMessage = 'Gagal menjalankan preview kamera: $e';
      });
    }
  }

  // Bergantian kamera depan dan belakang tanpa restart aplikasi.
  Future<void> _switchCamera() async {
    if (_cameras.length < 2) {
      Get.snackbar(
        'Kamera Tunggal',
        'Perangkat ini hanya memiliki 1 kamera.',
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    setState(() {
      _isCameraReady = false;
    });

    await _controller?.dispose();
    _controller = null;

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _startCamera(_cameras[_selectedCameraIndex]);
  }

  // Mengambil foto dan menampilkan thumbnail 60x60 di pojok kanan atas.
  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isTakingPicture) return;

    setState(() {
      _isTakingPicture = true;
    });

    try {
      final photo = await _controller!.takePicture();
      if (!mounted) return;
      setState(() {
        _capturedImage = photo;
      });
    } catch (e) {
      if (!mounted) return;
      Get.snackbar(
        'Gagal Mengambil Foto',
        '$e',
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }

  Widget _buildCapturedImage({BoxFit fit = BoxFit.cover}) {
    if (kIsWeb) {
      return Image.network(_capturedImage!.path, fit: fit);
    }
    return Image.file(File(_capturedImage!.path), fit: fit);
  }

  // Menampilkan foto full-size di ModalBottomSheet lengkap dengan tombol Close dan Gunakan Foto Ini.
  void _showCapturedPhotoSheet() {
    if (_capturedImage == null) return;
    final c = Get.find<FilmController>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.65,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: _buildCapturedImage(fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          c.setPosterPath(widget.filmId, _capturedImage!.path);
                          Get.back();
                          Get.back();
                          Get.snackbar(
                            'Poster Diperbarui',
                            'Foto berhasil disimpan sebagai poster film.',
                            backgroundColor: Colors.teal.shade700,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                            margin: const EdgeInsets.all(12),
                          );
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Gunakan Foto Ini'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.videocam_off_rounded,
                size: 52,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _initCamera,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isCameraReady || _controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Preview kamera aktif
        CameraPreview(_controller!),

        // Thumbnail 60x60 di pojok kanan atas setelah foto diambil
        if (_capturedImage != null)
          Positioned(
            top: 16,
            right: 16,
            child: GestureDetector(
              onTap: _showCapturedPhotoSheet,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _buildCapturedImage(fit: BoxFit.cover),
                ),
              ),
            ),
          ),

        // Kontrol kamera (Switch Camera + Capture) di bagian bawah
        Positioned(
          left: 0,
          right: 0,
          bottom: 24,
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: 'Ganti Kamera',
                    onPressed: _switchCamera,
                    icon: const Icon(
                      Icons.flip_camera_android_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 28),
                GestureDetector(
                  onTap: _isTakingPicture ? null : _takePicture,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3.5),
                    ),
                    child: _isTakingPicture
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                  ),
                ),
                const SizedBox(width: 76),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Ambil Foto Poster'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

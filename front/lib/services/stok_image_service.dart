import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StokImageService {
  StokImageService._();
  static final StokImageService instance = StokImageService._();

  static const String _prefixKey = 'stok_image_path_';
  final Map<int, String> _cache = {};

  /// Memuat semua mapping path gambar lokal ke cache memori
  Future<void> initCache() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_prefixKey)) {
        final idStr = key.substring(_prefixKey.length);
        final id = int.tryParse(idStr);
        final path = prefs.getString(key);
        if (id != null && path != null && path.isNotEmpty) {
          if (File(path).existsSync()) {
            _cache[id] = path;
          } else {
            await prefs.remove(key);
          }
        }
      }
    }
  }

  /// Mengambil path gambar lokal secara sinkron (jika ada & filenya eksis)
  String? getImagePathSync(int? idStok) {
    if (idStok == null) return null;
    final path = _cache[idStok];
    if (path != null && File(path).existsSync()) {
      return path;
    }
    return null;
  }

  /// Menyalin gambar pilihan user ke penyimpanan permanen aplikasi & menyimpannya
  Future<String?> saveImageForStok(int idStok, File sourceFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/stok_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      // Pertahankan ekstensi asli file gambar (.jpg, .png, .webp, .heic, dll.)
      final originalName = sourceFile.path.split(Platform.pathSeparator).last;
      final dotIndex = originalName.lastIndexOf('.');
      final ext = dotIndex != -1 ? originalName.substring(dotIndex) : '.jpg';

      final targetPath =
          '${imagesDir.path}/stok_${idStok}_${DateTime.now().millisecondsSinceEpoch}$ext';

      // Hapus file lama jika ada
      await deleteImageForStok(idStok);

      final savedFile = await sourceFile.copy(targetPath);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefixKey$idStok', savedFile.path);
      _cache[idStok] = savedFile.path;

      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  /// Menghapus gambar lokal milik stok tertentu
  Future<void> deleteImageForStok(int idStok) async {
    final prefs = await SharedPreferences.getInstance();
    final oldPath = prefs.getString('$_prefixKey$idStok') ?? _cache[idStok];
    if (oldPath != null) {
      final oldFile = File(oldPath);
      if (await oldFile.exists()) {
        await oldFile.delete();
      }
    }
    await prefs.remove('$_prefixKey$idStok');
    _cache.remove(idStok);
  }
}

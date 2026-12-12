import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola penyimpanan, caching, dan penghapusan gambar lokal untuk setiap item stok.
class StokImageService {
  StokImageService._();

  /// Instance singleton dari [StokImageService].
  static final StokImageService instance = StokImageService._();

  static const String _prefixKey = 'stok_image_path_';
  final Map<int, String> _cache = {};

  /// Memuat seluruh pemetaan lokasi file gambar stok dari penyimpanan lokal ke cache memori.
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

  /// Mengambil lokasi file gambar stok berdasarkan [idStok] secara sinkron,
  /// atau `null` jika tidak ditemukan.
  String? getImagePathSync(int? idStok) {
    if (idStok == null) return null;
    final path = _cache[idStok];
    if (path != null && File(path).existsSync()) {
      return path;
    }
    return null;
  }

  /// Menyalin [sourceFile] ke direktori penyimpanan permanen aplikasi untuk [idStok]
  /// dan mengembalikan lokasi file tersimpan, atau `null` jika gagal.
  Future<String?> saveImageForStok(int idStok, File sourceFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/stok_images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final originalName = sourceFile.path.split(Platform.pathSeparator).last;
      final dotIndex = originalName.lastIndexOf('.');
      final ext = dotIndex != -1 ? originalName.substring(dotIndex) : '.jpg';

      final targetPath =
          '${imagesDir.path}/stok_${idStok}_${DateTime.now().millisecondsSinceEpoch}$ext';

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

  /// Menghapus file gambar lokal dan data cache yang terkait dengan [idStok].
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

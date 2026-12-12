/// Merepresentasikan data bahan makanan beserta tanggal masuk, tanggal rusak, dan deskripsinya.
class BahanMakanan {
  final int? id;
  final String nama;
  final String tanggalMasuk;
  final String tanggalRusak;
  final String deskripsi;

  /// Membuat objek [BahanMakanan] baru dengan rincian nama, tanggal, dan deskripsi.
  BahanMakanan({
    this.id,
    required this.nama,
    required this.tanggalMasuk,
    required this.tanggalRusak,
    required this.deskripsi,
  });
}

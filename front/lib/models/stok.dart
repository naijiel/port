class Stok {
  final int? idStok;
  final int idUser;
  final int idKategori;
  final String? namaKategori;
  final String namaBahan;
  final String tanggalMasuk;
  final String tanggalPembusukan;
  final String deskripsi;
  final bool notifikasi3HariSebelum;
  final bool notifikasi1HariSebelum;
  final bool notifikasiHariPembusukan;
  final String statusStok;

  Stok({
    this.idStok,
    required this.idUser,
    required this.idKategori,
    this.namaKategori,
    required this.namaBahan,
    required this.tanggalMasuk,
    required this.tanggalPembusukan,
    required this.deskripsi,
    this.notifikasi3HariSebelum = false,
    this.notifikasi1HariSebelum = false,
    this.notifikasiHariPembusukan = false,
    this.statusStok = 'AKTIF',
  });

  static bool _parseBool(dynamic val) {
    if (val is bool) return val;
    if (val is num) return val != 0;
    if (val is String) return val.toLowerCase() == 'true' || val == '1';
    return false;
  }

  factory Stok.fromJson(Map<String, dynamic> json) {
    return Stok(
      idStok: json['id_stok'],
      idUser: json['id_user'] ?? 0,
      idKategori: json['id_kategori'] ?? 1,
      namaKategori: json['kategori'] != null
          ? json['kategori']['nama_kategori']
          : null,
      namaBahan: json['nama_bahan'] ?? '',
      tanggalMasuk: json['tanggal_masuk'] ?? '',
      tanggalPembusukan: json['tanggal_pembusukan'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      notifikasi3HariSebelum: _parseBool(json['notifikasi_3_hari_sebelum']),
      notifikasi1HariSebelum: _parseBool(json['notifikasi_1_hari_sebelum']),
      notifikasiHariPembusukan: _parseBool(json['notifikasi_hari_pembusukan']),
      statusStok: json['status_stok'] ?? 'AKTIF',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': idUser,
      'id_kategori': idKategori,
      'nama_bahan': namaBahan,
      'tanggal_masuk': tanggalMasuk,
      'tanggal_pembusukan': tanggalPembusukan,
      'deskripsi': deskripsi,
      'notifikasi_3_hari_sebelum': notifikasi3HariSebelum,
      'notifikasi_1_hari_sebelum': notifikasi1HariSebelum,
      'notifikasi_hari_pembusukan': notifikasiHariPembusukan,
      'status_stok': statusStok,
    };
  }
}

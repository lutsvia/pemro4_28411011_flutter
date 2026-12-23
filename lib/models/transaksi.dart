class Transaksi {
  final String id;
  final String keterangan;
  final String kategori; // Servis, Sparepart, Gaji, Operasional
  final bool isPemasukan;
  final int nominal;
  final DateTime tanggal;
  final int? kategoriId;

  Transaksi({
    required this.id,
    required this.keterangan,
    required this.kategori,
    required this.isPemasukan,
    required this.nominal,
    required this.tanggal,
    this.kategoriId,
  });

  /// Bentuk JSON dari backend:
  /// { id, keterangan, nominal, tanggal, kategori: { nama, tipe } }
  factory Transaksi.fromJson(Map<String, dynamic> json) {
    final kategori = json['kategori'] as Map<String, dynamic>?;
    return Transaksi(
      id: json['id'].toString(),
      keterangan: json['keterangan'] as String,
      kategori: (kategori?['nama'] as String?) ?? '-',
      isPemasukan: kategori?['tipe'] == 'pemasukan',
      nominal: (json['nominal'] as num).round(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      kategoriId: json['kategori_id'] as int?,
    );
  }
}

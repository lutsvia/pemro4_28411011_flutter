class Kategori {
  final int id;
  final String nama;
  final String tipe; // pemasukan / pengeluaran

  Kategori({required this.id, required this.nama, required this.tipe});

  factory Kategori.fromJson(Map<String, dynamic> json) => Kategori(
    id: json['id'] as int,
    nama: json['nama'] as String,
    tipe: json['tipe'] as String,
  );
}

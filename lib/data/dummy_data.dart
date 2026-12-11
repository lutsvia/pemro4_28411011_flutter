import '../models/transaksi.dart';

/// Data dummy transaksi (belum terhubung ke API/database).
final List<Transaksi> dummyTransaksi = [
  Transaksi(
    id: '1',
    keterangan: 'Servis Honda',
    kategori: 'Servis',
    isPemasukan: true,
    nominal: 150000,
    tanggal: DateTime(2026, 10, 25),
  ),
  Transaksi(
    id: '2',
    keterangan: 'Ganti oli Motor yamaha',
    kategori: 'Servis',
    isPemasukan: true,
    nominal: 85000,
    tanggal: DateTime(2026, 10, 26),
  ),
  Transaksi(
    id: '3',
    keterangan: 'Beli kampas rem (stok)',
    kategori: 'Sparepart',
    isPemasukan: false,
    nominal: 320000,
    tanggal: DateTime(2026, 10, 27),
  ),
  Transaksi(
    id: '4',
    keterangan: 'Gaji mekanik',
    kategori: 'Gaji',
    isPemasukan: false,
    nominal: 1500000,
    tanggal: DateTime(2026, 10, 28),
  ),
];

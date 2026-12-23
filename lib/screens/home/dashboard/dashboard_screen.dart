import 'package:flutter/material.dart';
import '../../../models/transaksi.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/format.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/transaksi_tile.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _apiService = ApiService();
  late Future<List<Transaksi>> _futureTransaksi;

  @override
  void initState() {
    super.initState();
    _futureTransaksi = _apiService.getTransaksiList();
    ApiService.perubahan.addListener(_muatUlang);
  }

  @override
  void dispose() {
    ApiService.perubahan.removeListener(_muatUlang);
    super.dispose();
  }

  Future<void> _muatUlang() async {
    setState(() {
      _futureTransaksi = _apiService.getTransaksiList();
    });
  }

  Widget _buildRingkasan(int pemasukan, int pengeluaran) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.yellow,
        boxShadow: [BoxShadow(color: AppColors.gray, offset: Offset(6, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SALDO',
            style: TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
            ),
          ),
          Text(
            rupiah(pemasukan - pengeluaran),
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pemasukan: ${rupiah(pemasukan)}',
            style: const TextStyle(color: AppColors.black),
          ),
          Text(
            'Pengeluaran: ${rupiah(pengeluaran)}',
            style: const TextStyle(color: AppColors.black),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KEUANGAN BENGKEL')),
      body: FutureBuilder<List<Transaksi>>(
        future: _futureTransaksi,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat data: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _muatUlang,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final daftar = snapshot.data!;
          final pemasukan = daftar
              .where((t) => t.isPemasukan)
              .fold(0, (sum, t) => sum + t.nominal);
          final pengeluaran = daftar
              .where((t) => !t.isPemasukan)
              .fold(0, (sum, t) => sum + t.nominal);

          return RefreshIndicator(
            onRefresh: _muatUlang,
            child: ListView(
              children: [
                const StripeBar(height: 8),
                _buildRingkasan(pemasukan, pengeluaran),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'TRANSAKSI TERBARU',
                    style: TextStyle(
                      color: AppColors.amber,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                ...daftar.take(3).map((t) => TransaksiTile(transaksi: t)),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

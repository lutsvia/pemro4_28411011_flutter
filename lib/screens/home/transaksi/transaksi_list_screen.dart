import 'package:flutter/material.dart';
import '../../../models/transaksi.dart';
import '../../../services/api_service.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/transaksi_tile.dart';

class TransaksiListScreen extends StatefulWidget {
  const TransaksiListScreen({super.key});

  @override
  State<TransaksiListScreen> createState() => _TransaksiListScreenState();
}

class _TransaksiListScreenState extends State<TransaksiListScreen> {
  final _apiService = ApiService();
  late Future<List<Transaksi>> _futureTransaksi;

  @override
  void initState() {
    super.initState();
    _futureTransaksi = _apiService.getTransaksiList();
  }

  Future<void> _muatUlang() async {
    setState(() {
      _futureTransaksi = _apiService.getTransaksiList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SEMUA TRANSAKSI')),
      body: Column(
        children: [
          const StripeBar(height: 8),
          Expanded(
            child: FutureBuilder<List<Transaksi>>(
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
                if (daftar.isEmpty) {
                  return const Center(child: Text('Belum ada transaksi'));
                }

                return RefreshIndicator(
                  onRefresh: _muatUlang,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: daftar.length,
                    itemBuilder: (context, i) =>
                        TransaksiTile(transaksi: daftar[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

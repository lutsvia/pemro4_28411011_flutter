import 'package:flutter/material.dart';
import '../../../models/transaksi.dart';
import '../../../services/api_service.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/transaksi_tile.dart';
import 'transaksi_form_screen.dart';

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

  void _bukaForm([Transaksi? transaksi]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransaksiFormScreen(transaksi: transaksi),
      ),
    );
  }

  Future<void> _hapus(Transaksi t) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text(t.keterangan),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _apiService.hapusTransaksi(t.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SEMUA TRANSAKSI')),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaForm,
        tooltip: 'Tambah transaksi',
        child: const Icon(Icons.add),
      ),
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
                        TransaksiTile(
                      transaksi: daftar[i],
                      onTap: () => _bukaForm(daftar[i]),
                      onHapus: () => _hapus(daftar[i]),
                    ),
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/kategori.dart';
import '../../../models/transaksi.dart';
import '../../../services/api_service.dart';
import '../../../utils/format.dart';
import '../../../widgets/app_widgets.dart';

/// Form tambah (transaksi == null) dan ubah transaksi.
class TransaksiFormScreen extends StatefulWidget {
  final Transaksi? transaksi;
  const TransaksiFormScreen({super.key, this.transaksi});

  @override
  State<TransaksiFormScreen> createState() => _TransaksiFormScreenState();
}

class _TransaksiFormScreenState extends State<TransaksiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  late final _keterangan = TextEditingController(
    text: widget.transaksi?.keterangan,
  );
  late final _nominal = TextEditingController(
    text: widget.transaksi?.nominal.toString(),
  );
  late DateTime _tanggal = widget.transaksi?.tanggal ?? DateTime.now();
  late int? _kategoriId = widget.transaksi?.kategoriId;
  late Future<List<Kategori>> _futureKategori = _apiService.getKategoriList();
  bool _menyimpan = false;

  @override
  void dispose() {
    _keterangan.dispose();
    _nominal.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (hasil != null && mounted) setState(() => _tanggal = hasil);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await _apiService.simpanTransaksi(
        id: widget.transaksi?.id,
        kategoriId: _kategoriId!,
        keterangan: _keterangan.text.trim(),
        nominal: int.parse(_nominal.text),
        tanggal: _tanggal,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaksi == null ? 'TAMBAH TRANSAKSI' : 'UBAH TRANSAKSI',
        ),
      ),
      body: FutureBuilder<List<Kategori>>(
        future: _futureKategori,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gagal memuat kategori: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => setState(() {
                      _futureKategori = _apiService.getKategoriList();
                    }),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _kategoriId,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final k in snapshot.data!)
                      DropdownMenuItem(
                        value: k.id,
                        child: Text('${k.nama} (${k.tipe})'),
                      ),
                  ],
                  onChanged: (v) => _kategoriId = v,
                  validator: (v) => v == null ? 'Pilih kategori' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _keterangan,
                  maxLength: 255,
                  decoration: const InputDecoration(labelText: 'Keterangan'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Keterangan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nominal,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(13),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Nominal',
                    prefixText: 'Rp ',
                  ),
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                      ? 'Nominal harus lebih dari 0'
                      : null,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal'),
                  subtitle: Text(tanggalPendek(_tanggal)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pilihTanggal,
                ),
                const SizedBox(height: 16),
                SlantedButton(
                  label: 'Simpan',
                  loading: _menyimpan,
                  onPressed: _simpan,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

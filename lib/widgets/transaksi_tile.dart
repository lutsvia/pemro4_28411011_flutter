import 'package:flutter/material.dart';

import '../models/transaksi.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class TransaksiTile extends StatelessWidget {
  final Transaksi transaksi; 
  final VoidCallback? onTap;
  final VoidCallback? onHapus;
  const TransaksiTile({
    super.key,
    required this.transaksi,
    this.onTap,
    this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final warna = transaksi.isPemasukan ? Colors.greenAccent : Colors.redAccent;
    final tanda = transaksi.isPemasukan ? '+' : '-';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkGray,
        border: Border(left: BorderSide(color: warna, width: 4)),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(transaksi.keterangan),
        subtitle: Text(
          '${transaksi.kategori} • ${tanggalPendek(transaksi.tanggal)}',
          style: const TextStyle(color: AppColors.gray),
        ),
                trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$tanda${rupiah(transaksi.nominal)}',
              style: TextStyle(color: warna, fontWeight: FontWeight.bold),
            ),
            if (onHapus != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus',
                onPressed: onHapus,
              ),
          ],
        ),
      ),
    );
  }
}

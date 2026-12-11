import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'transaksi/transaksi_list_screen.dart';
import 'profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _halaman = [
    DashboardScreen(),
    TransaksiListScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // IndexedStack menjaga state tiap tab saat berpindah (lihat Pertemuan 7).
    return Scaffold(
      body: IndexedStack(index: _index, children: _halaman),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.black),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppColors.black),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.black),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/app_widgets.dart';
import 'update_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _apiService = ApiService();
  late Future<User> _futureProfile;

  @override
  void initState() {
    super.initState();
    _futureProfile = _apiService.getProfile();
  }

  Future<void> _logout() async {
    await _apiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _bukaUbahProfil(User user) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => UpdateProfileScreen(user: user)),
    );
    if (!mounted) return;
    if (berubah == true) {
      setState(() {
        _futureProfile = _apiService.getProfile();
      });
    }
  }

  Widget _buildMenuUbahProfil(User user) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.darkGray,
        border: Border(left: BorderSide(color: AppColors.amber, width: 4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _bukaUbahProfil(user),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.edit_outlined, color: AppColors.amber),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Ubah Profil & Password',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.gray),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String nama) {
    final inisial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: AppColors.yellow,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gray, width: 4),
      ),
      alignment: Alignment.center,
      child: Text(
        inisial,
        style: const TextStyle(
          color: AppColors.black,
          fontSize: 48,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildProfil(User user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          _buildAvatar(user.nama),
          const SizedBox(height: 16),
          Text(
            user.nama.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.yellow,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 1.5,
            ),
          ),
          const Text(
            'Pemilik Bengkel',
            style: TextStyle(color: AppColors.gray),
          ),
          const SizedBox(height: 28),
          _InfoTile(
            icon: Icons.person_outline,
            label: 'Nama',
            value: user.nama,
          ),
          _InfoTile(
            icon: Icons.alternate_email,
            label: 'Email',
            value: user.email,
          ),
          const _InfoTile(
            icon: Icons.build_circle_outlined,
            label: 'Bengkel',
            value: 'Arya Motor',
          ),
          const SizedBox(height: 4),
          _buildMenuUbahProfil(user),
          const SizedBox(height: 32),
          SlantedButton(label: 'Keluar', outlined: true, onPressed: _logout),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PROFIL SAYA')),
      body: Column(
        children: [
          const StripeBar(height: 8),
          Expanded(
            child: FutureBuilder<User>(
              future: _futureProfile,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Gagal memuat profil: ${snapshot.error}'),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _logout,
                          child: const Text('Kembali ke Login'),
                        ),
                      ],
                    ),
                  );
                }
                return _buildProfil(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: AppColors.darkGray,
        border: Border(left: BorderSide(color: AppColors.yellow, width: 4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.amber),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.gray,
                    fontSize: 11,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

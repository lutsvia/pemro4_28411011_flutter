import 'package:flutter/material.dart';

import '../../../models/user_model.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/validators.dart';
import '../../../widgets/app_widgets.dart';

class UpdateProfileScreen extends StatefulWidget {
  final User user;
  const UpdateProfileScreen({super.key, required this.user});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _apiService = ApiService();
  final _formProfilKey = GlobalKey<FormState>();
  final _formPasswordKey = GlobalKey<FormState>();
  late final _namaController = TextEditingController(text: widget.user.nama);
  late final _emailController = TextEditingController(text: widget.user.email);
  final _passwordLamaController = TextEditingController();
  final _passwordBaruController = TextEditingController();
  bool _savingProfil = false;
  bool _savingPassword = false;
  bool _hidePassLama = true;
  bool _hidePassBaru = true;

  Future<void> _simpanProfil() async {
    if (!_formProfilKey.currentState!.validate()) return;
    setState(() => _savingProfil = true);
    try {
      await _apiService.updateProfile(
        _namaController.text.trim(),
        _emailController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
      // Kirim true ke ProfileScreen sebagai sinyal "data berubah, muat ulang".
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _savingProfil = false);
    }
  }

  Future<void> _simpanPassword() async {
    if (!_formPasswordKey.currentState!.validate()) return;
    setState(() => _savingPassword = true);
    try {
      await _apiService.updatePassword(
        _passwordLamaController.text,
        _passwordBaruController.text,
      );
      if (!mounted) return;
      _passwordLamaController.clear();
      _passwordBaruController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diperbarui')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  Widget _buildJudul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        teks,
        style: const TextStyle(
          color: AppColors.yellow,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildFormProfil() {
    return Form(
      key: _formProfilKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildJudul('DATA PROFIL'),
          TextFormField(
            controller: _namaController,
            textCapitalization: TextCapitalization.words,
            decoration: AppTheme.input('Nama', Icons.person_outline),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: AppTheme.input('Email', Icons.alternate_email),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Email wajib diisi';
              if (!emailValid(v)) return 'Format email tidak valid';
              return null;
            },
          ),
          const SizedBox(height: 24),
          SlantedButton(
            label: 'Simpan Profil',
            loading: _savingProfil,
            onPressed: _simpanProfil,
          ),
        ],
      ),
    );
  }

  Widget _buildFormPassword() {
    return Form(
      key: _formPasswordKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildJudul('UBAH PASSWORD'),
          TextFormField(
            controller: _passwordLamaController,
            obscureText: _hidePassLama,
            decoration: AppTheme.input(
              'Password lama',
              Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                  _hidePassLama ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.gray,
                ),
                onPressed: () => setState(() => _hidePassLama = !_hidePassLama),
              ),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Password lama wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordBaruController,
            obscureText: _hidePassBaru,
            decoration: AppTheme.input(
              'Password baru',
              Icons.lock_reset,
              suffix: IconButton(
                icon: Icon(
                  _hidePassBaru ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.gray,
                ),
                onPressed: () => setState(() => _hidePassBaru = !_hidePassBaru),
              ),
            ),
            validator: (v) {
              if (v == null || v.length < 6) return 'Minimal 6 karakter';
              if (v == _passwordLamaController.text) {
                return 'Password baru tidak boleh sama dengan yang lama';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SlantedButton(
            label: 'Ubah Password',
            outlined: true,
            loading: _savingPassword,
            onPressed: _simpanPassword,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UBAH PROFIL')),
      body: Column(
        children: [
          const StripeBar(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildFormProfil(),
                const Divider(height: 48, color: AppColors.gray),
                _buildFormPassword(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordLamaController.dispose();
    _passwordBaruController.dispose();
    super.dispose();
  }
}

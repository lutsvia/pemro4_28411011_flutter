import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/app_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _loading = false;
  bool _hidePass = true;

  Future<void> _prosesRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _apiService.register(
        _namaController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun berhasil dibuat, silakan login')),
      );
      Navigator.pop(context); // kembali ke Login
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        Text(
          'BUAT AKUN BARU',
          style: TextStyle(
            color: AppColors.yellow,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          'Isi data di bawah untuk mulai mencatat keuangan.',
          style: TextStyle(color: AppColors.gray),
        ),
      ],
    );
  }

  Widget _buildNamaField() {
    return TextFormField(
      controller: _namaController,
      textCapitalization: TextCapitalization.words,
      decoration: AppTheme.input('Nama lengkap', Icons.person_outline),
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: AppTheme.input('Email', Icons.alternate_email),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Email wajib diisi';
        if (!emailValid(v)) return 'Format email tidak valid';
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _hidePass,
      decoration: AppTheme.input(
        'Password',
        Icons.lock_outline,
        suffix: IconButton(
          icon: Icon(
            _hidePass ? Icons.visibility_off : Icons.visibility,
            color: AppColors.gray,
          ),
          onPressed: () => setState(() => _hidePass = !_hidePass),
        ),
      ),
      validator: (v) =>
          (v == null || v.length < 6) ? 'Password minimal 6 karakter' : null,
    );
  }

  Widget _buildRegisterButton() {
    return SlantedButton(
      label: 'Daftar',
      loading: _loading,
      onPressed: _prosesRegister,
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sudah punya akun?',
          style: TextStyle(color: AppColors.gray),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Masuk',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DAFTAR AKUN')),
      body: SafeArea(
        child: Column(
          children: [
            const StripeBar(height: 8),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      _buildNamaField(),
                      const SizedBox(height: 16),
                      _buildEmailField(),
                      const SizedBox(height: 16),
                      _buildPasswordField(),
                      const SizedBox(height: 28),
                      _buildRegisterButton(),
                      const SizedBox(height: 16),
                      _buildLoginLink(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

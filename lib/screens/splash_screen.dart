import 'package:flutter/material.dart';

import '../services/token_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    final intro = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _fade = intro;
    _slide = Tween<Offset>(
      begin: const Offset(-0.3, 0), // meluncur dari kiri
      end: Offset.zero,
    ).animate(intro);

    // Setelah animasi selesai, cek token seperti di Pertemuan 7.
    _ctrl.forward().whenComplete(_cekTokenTersimpan);
  }

  Future<void> _cekTokenTersimpan() async {
    final token = await TokenStorage.ambil();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, token == null ? '/login' : '/home');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Column(
          children: [
            const StripeBar(height: 12),
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        AppLogo(width: 300),
                        SizedBox(height: 20),
                        Text(
                          'SISTEM KEUANGAN BENGKEL',
                          style: TextStyle(
                            color: AppColors.gray,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _ctrl,
                    builder: (context, _) => SizedBox(
                      height: 14,
                      width: double.infinity,
                      child: CustomPaint(painter: StripePainter(_ctrl.value)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'MEMUAT...',
                    style: TextStyle(
                      color: AppColors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

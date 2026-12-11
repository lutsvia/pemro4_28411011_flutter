import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Logo aplikasi (dari assets/images/logo.png).
class AppLogo extends StatelessWidget {
  final double width;
  const AppLogo({super.key, this.width = 240});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => SizedBox(
        width: width,
        child: const Text(
          'ARYA MOTOR',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.yellow,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class SlantedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool loading; // true -> tampil indikator & tombol tidak bisa ditekan

  const SlantedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = outlined ? Colors.transparent : AppColors.yellow;
    final fg = outlined ? AppColors.yellow : AppColors.black;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Transform(
        transform: Matrix4.skewX(-0.25),
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: AppColors.yellow, width: 2),
            boxShadow: outlined
                ? null
                : const [BoxShadow(color: AppColors.gray, offset: Offset(5, 5))],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: loading ? null : onPressed,
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: Center(
                  child: Transform(
                    transform: Matrix4.skewX(0.25),
                    alignment: Alignment.center,
                    child: loading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: fg,
                            ),
                          )
                        : Text(
                            label.toUpperCase(),
                            style: TextStyle(
                              color: fg,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 1.5,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StripePainter extends CustomPainter {
  final double progress; // 0.0 - 1.0
  StripePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.darkGray);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.yellow);

    final stripe = Paint()..color = AppColors.black;
    const gap = 24.0;
    for (double x = -size.height; x < size.width + size.height; x += gap) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + 10, size.height)
        ..lineTo(x + 10 + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(StripePainter old) => old.progress != progress;
}

class StripeBar extends StatelessWidget {
  final double height;
  const StripeBar({super.key, this.height = 10});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: StripePainter(1)),
    );
  }
}

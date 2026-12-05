import 'dart:math';
import 'package:material_ui/material_ui.dart';

/// A short welcome note shown on every app launch: it fades in with a soft glow,
/// pulses gently, then fades out by itself. It ignores touches, so the app stays usable.
class WelcomeGlow extends StatefulWidget {
  const WelcomeGlow({super.key});
  @override
  State<WelcomeGlow> createState() => _WelcomeGlowState();
}

class _WelcomeGlowState extends State<WelcomeGlow> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 4500));
  bool gone = false;

  @override
  void initState() {
    super.initState();
    c.forward().whenComplete(() {
      if (mounted) setState(() => gone = true);
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  // 0 -> 1 over the first 10%, hold, then 1 -> 0 over the last 15%.
  double _opacity(double t) {
    if (t < 0.10) return Curves.easeOut.transform(t / 0.10);
    if (t > 0.85) return Curves.easeIn.transform(1 - (t - 0.85) / 0.15);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    if (gone) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: c,
        builder: (context, _) {
          final t = c.value;
          final pulse = 0.5 + 0.5 * sin(t * 2 * pi * 2); // two soft pulses
          final glow = 14 + 22 * pulse;
          return Align(
            alignment: const Alignment(0, -0.35),
            child: Opacity(
              opacity: _opacity(t),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 26),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                  decoration: BoxDecoration(
                    color: cs.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.35 + 0.3 * pulse)),
                    boxShadow: [
                      BoxShadow(
                          color: cs.primary.withValues(alpha: 0.28 + 0.22 * pulse),
                          blurRadius: glow,
                          spreadRadius: 2 + 4 * pulse),
                    ],
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('بسم الله الرحمن الرحيم',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700, color: cs.primary)),
                    const SizedBox(height: 12),
                    Text(
                        'هذا التطبيق صدقة جارية عن صاحبه وعن والدته.\nإن نفعك فادعُ لوالدته بالرحمة وادعُ له بالتوفيق وتيسير حاله.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, height: 1.7, color: cs.onSurface)),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

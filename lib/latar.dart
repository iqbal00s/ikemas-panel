import 'package:flutter/material.dart';

// Bulatan latar yang bergerak pelan
class LatarBulat extends StatefulWidget {
  final Widget child;
  const LatarBulat({super.key, required this.child});

  @override
  State<LatarBulat> createState() => _LatarBulatState();
}

class _LatarBulatState extends State<LatarBulat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bulat(double ukuran, Color warna) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_c.value);
                return Stack(
                  children: [
                    Positioned(
                      right: -90 + 16 * t,
                      top: -110 - 18 * t,
                      child: _bulat(340, const Color(0xFFDCEBFF)),
                    ),
                    Positioned(
                      right: 140 - 12 * t,
                      bottom: 60 + 16 * t,
                      child: _bulat(100, const Color(0xFFFFE7A3)),
                    ),
                    Positioned(
                      left: -30 + 10 * t,
                      bottom: 200 - 14 * t,
                      child: _bulat(70, const Color(0xFFFFD9CF)),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
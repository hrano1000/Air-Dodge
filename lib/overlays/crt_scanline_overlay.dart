import 'package:flutter/material.dart';

class CRTScanlineOverlay extends StatelessWidget {
  final Widget child;
  final double opacity;

  const CRTScanlineOverlay({
    super.key,
    required this.child,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        // Scanline effect
        IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: opacity),
                  Colors.transparent,
                  Colors.black.withValues(alpha: opacity),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.1, 0.2, 0.3, 0.4],
                tileMode: TileMode.repeated,
              ),
            ),
          ),
        ),
        // Vignette effect
        IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                ],
                stops: const [0.6, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

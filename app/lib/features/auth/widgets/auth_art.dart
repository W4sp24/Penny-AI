import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared-screen-components/shared_components.dart';

/// The picture above the sign-in form: the wordmark, a receipt being
/// scanned, a sentence told to Penny, and the transaction they become.
/// Purely decorative. Drawn on a 390-wide canvas and scaled to the phone.
class AuthArt extends StatelessWidget {
  const AuthArt({super.key});

  static double _degrees(double d) => d * pi / 180;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.only(top: max(0, top - 36)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: FittedBox(
            fit: BoxFit.fitWidth,
            child: SizedBox(
              width: 390,
              height: 322,
              // The art's text is part of a picture, so it ignores text scale.
              child: MediaQuery.withNoTextScaling(
                child: Stack(
                  children: [
                    Positioned(
                      left: -90,
                      top: 20,
                      child: _glow(Colors.white54, 300),
                    ),
                    Positioned(
                      right: -110,
                      top: 40,
                      child: _glow(const Color(0x3800C27A), 280),
                    ),
                    Positioned(
                      left: 45,
                      top: 80,
                      child: _ring(300, 0x8CFFFFFF),
                    ),
                    Positioned(
                      left: 85,
                      top: 120,
                      child: _ring(220, 0x73FFFFFF),
                    ),
                    const Positioned(left: 24, top: 56, child: PennyLogo()),
                    Positioned(
                      left: 34,
                      top: 118,
                      child: ExcludeSemantics(
                        child: Transform.rotate(
                          angle: _degrees(-7),
                          child: const _Receipt(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 150,
                      top: 100,
                      child: ExcludeSemantics(
                        child: Transform.rotate(
                          angle: _degrees(4),
                          child: const _Bubble(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 196,
                      top: 188,
                      child: ExcludeSemantics(
                        child: Transform.rotate(
                          angle: _degrees(-3),
                          child: const _Result(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _glow(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );

  static Widget _ring(double size, int color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Color(color)),
    ),
  );
}

class _Receipt extends StatelessWidget {
  const _Receipt();

  @override
  Widget build(BuildContext context) {
    Widget line(double width) => Container(
      width: width,
      height: 4,
      margin: const EdgeInsets.only(top: 7),
      decoration: BoxDecoration(
        color: AppColors.hairline,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return Container(
      width: 132,
      height: 172,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33006446),
            offset: Offset(0, 18),
            blurRadius: 36,
          ),
        ],
      ),
      child: ScanBrackets(
        arm: 16,
        radius: 7,
        stroke: 3,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  'JOLLIBEE',
                  style: AppText.caption1.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              line(100),
              line(70),
              line(100),
              line(56),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      'TOTAL',
                      style: AppText.caption2.copyWith(
                        color: AppColors.inkSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '₱486',
                    style: AppText.headline.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 206,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFAF8FF), Color(0xFFECE6FF)],
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20))
            .copyWith(bottomLeft: const Radius.circular(6)),
        border: Border.all(color: AppColors.pennyEdge, width: 0.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x386D4AFF),
            offset: Offset(0, 16),
            blurRadius: 32,
          ),
        ],
      ),
      child: Row(
        children: [
          const IconTile.penny(size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'lunch 180 at Jollibee',
                style: AppText.subheadline.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 158,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xEBFFFFFF),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E006446),
            offset: Offset(0, 14),
            blurRadius: 28,
          ),
        ],
      ),
      child: Row(
        children: [
          const IconTile(
            icon: Icons.restaurant_outlined,
            color: AppColors.green,
            size: 38,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: FittedBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Food',
                    style: AppText.subheadline.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '₱180.00',
                    style: AppText.subheadline.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppText.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

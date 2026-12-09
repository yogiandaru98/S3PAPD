import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Monogram tiga batang: tiga tahap kerja yang bergerak naik.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 40,
    this.onDark = false,
    this.showBackground = true,
  });

  final double size;
  final bool onDark;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final barColor = onDark ? Colors.white : AppColors.navy800;
    final borderColor = onDark
        ? Colors.white.withValues(alpha: 0.22)
        : AppColors.navy700.withValues(alpha: 0.18);
    final bg = showBackground
        ? (onDark ? Colors.white.withValues(alpha: 0.08) : AppColors.navy100)
        : Colors.transparent;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: borderColor),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(size * 0.095, size * 0.38, barColor),
              SizedBox(width: size * 0.09),
              _bar(size * 0.095, size * 0.6, barColor),
              SizedBox(width: size * 0.09),
              _bar(size * 0.095, size * 0.45, barColor),
            ],
          ),
          Positioned(
            top: size * 0.22,
            right: size * 0.24,
            child: Container(
              width: size * 0.105,
              height: size * 0.105,
              decoration: const BoxDecoration(
                color: AppColors.cyan400,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(double width, double height, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(width),
      ),
    );
  }
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.onDark = false,
    this.markSize = 42,
    this.compact = false,
  });

  final bool onDark;
  final double markSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        onDark ? Colors.white : Theme.of(context).colorScheme.onSurface;
    final subtitleColor =
        onDark ? Colors.white.withValues(alpha: 0.58) : AppColors.muted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: markSize, onDark: onDark),
        SizedBox(width: compact ? 9 : 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'S3PAPD',
              style: TextStyle(
                color: titleColor,
                fontSize: compact ? 17 : 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
                height: 1.1,
              ),
            ),
            if (!compact)
              Text(
                'Diskominfo Lampung Utara',
                style: TextStyle(
                  color: subtitleColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.1,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// CinemaNote brand mark ("cn" logo).
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.258),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.18),
            blurRadius: size * 0.45,
          ),
        ],
      ),
      child: Image.asset(
        'assets/branding/cinemanote_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'CinemaNote logo',
      ),
    );
  }
}

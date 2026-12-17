import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Displays the unique Paw Rescue app icon with a graceful vector fallback.
class PawRescueLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showShadow;

  const PawRescueLogo({
    super.key,
    this.size = 72,
    this.borderRadius = 18,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          'assets/images/paw_rescue_icon.png',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _FallbackPawEmblem(size: size),
        ),
      ),
    );
  }
}

class _FallbackPawEmblem extends StatelessWidget {
  final double size;

  const _FallbackPawEmblem({required this.size});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.shield,
          size: size * 0.72,
          color: Colors.white.withValues(alpha: 0.16),
        ),
        Icon(
          Icons.pets,
          size: size * 0.52,
          color: Colors.white,
        ),
        Positioned(
          right: size * 0.14,
          bottom: size * 0.14,
          child: Container(
            padding: EdgeInsets.all(size * 0.04),
            decoration: const BoxDecoration(
              color: AppTheme.accentAmber,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.favorite,
              size: size * 0.16,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

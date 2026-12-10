import 'package:flutter/material.dart';
import 'package:save_it/core/theme/app_colors.dart';

/// Seamless doodle wallpaper from the v3 pattern pack.
///
/// The tile is 2048 px, so [DecorationImage.scale] of 2 draws it at 1024
/// logical pixels and it does not repeat inside one phone. Swap [tileAsset]
/// for the green tile in `docs/design/save-it-doodle-pattern-v3` if the ink
/// changes.
class DoodleBackground extends StatelessWidget {
  const DoodleBackground({required this.child, super.key});

  final Widget child;

  static const tileAsset = 'assets/pattern/pattern-tile-terracotta.png';
  static const opacity = 0.20;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        image: DecorationImage(
          image: AssetImage(tileAsset),
          repeat: ImageRepeat.repeat,
          scale: 2,
          opacity: opacity,
          alignment: Alignment.topLeft,
        ),
      ),
      child: child,
    );
  }
}

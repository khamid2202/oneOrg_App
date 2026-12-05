import 'dart:ui';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Paints the applied theme pack's photo behind a page, as on the web: a
/// soft blurred photo under a veil of the pack's tint, a little clearer at
/// the top like the web's header banner. Without a pack photo it is just
/// [child].
///
/// Each page paints its own, so pages sliding over each other stay opaque.
class PackBackdrop extends StatelessWidget {
  const PackBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = packStyleOf(context);
    final photo = style?.photo;
    if (style == null || photo == null) return child;
    final theme = Theme.of(context);
    final veil = style.veil;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: style.background),
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Image(
            image: photo,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.25],
              colors: [
                style.background.withValues(alpha: veil * 0.7),
                style.background.withValues(alpha: veil),
              ],
            ),
          ),
        ),
        Theme(
          data: theme.copyWith(
            scaffoldBackgroundColor: Colors.transparent,
            appBarTheme: theme.appBarTheme.copyWith(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

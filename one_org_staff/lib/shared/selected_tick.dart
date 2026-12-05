import 'package:flutter/material.dart';

/// The tick badge that marks the chosen option in a picker.
class SelectedTick extends StatelessWidget {
  const SelectedTick({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Icon(Icons.check_rounded, size: size * 0.65, color: Colors.white),
  );
}

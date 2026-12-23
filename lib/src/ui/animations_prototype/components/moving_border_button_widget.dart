import 'dart:math';

import 'package:flutter/material.dart';

/// A button whose edge has a light running around it, for the one action
/// that matters most on a page. The light stands still when animations are
/// off.
class MovingBorderButtonWidget extends StatefulWidget {
  const MovingBorderButtonWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.lapDuration = const Duration(seconds: 3),
    this.borderWidth = 2,
  });

  final String label;

  final VoidCallback onPressed;

  final Duration lapDuration;

  final double borderWidth;

  @override
  State<MovingBorderButtonWidget> createState() =>
      _MovingBorderButtonWidgetState();
}

class _MovingBorderButtonWidgetState extends State<MovingBorderButtonWidget>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: widget.lapDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
      return;
    }

    controller.repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: SweepGradient(
              transform: GradientRotation(controller.value * 2 * pi),
              colors: [
                colorScheme.primary,
                colorScheme.outline,
                colorScheme.tertiary,
                colorScheme.outline,
                colorScheme.primary,
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.borderWidth),
            child: child,
          ),
        );
      },
      child: Material(
        color: colorScheme.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: widget.onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            child: Text(
              widget.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

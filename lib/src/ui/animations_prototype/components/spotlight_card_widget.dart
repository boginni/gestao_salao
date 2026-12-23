import 'package:flutter/material.dart';

/// A card with a soft light that follows the pointer, or the finger while
/// it touches. No light when animations are off.
class SpotlightCardWidget extends StatefulWidget {
  const SpotlightCardWidget({
    super.key,
    required this.child,
    this.lightRadius = 0.8,
    this.fadeDuration = const Duration(milliseconds: 200),
  });

  final Widget child;

  /// Of the card's size, as in [RadialGradient.radius].
  final double lightRadius;

  final Duration fadeDuration;

  @override
  State<SpotlightCardWidget> createState() => _SpotlightCardWidgetState();
}

class _SpotlightCardWidgetState extends State<SpotlightCardWidget> {
  /// Only moves the light, like an animation controller would.
  final pointerPosition = ValueNotifier<Offset?>(null);

  void movePointer(Offset position) {
    pointerPosition.value = position;
  }

  void removePointer() {
    pointerPosition.value = null;
  }

  @override
  void dispose() {
    pointerPosition.dispose();
    super.dispose();
  }

  Alignment lightCenterIn(Size size) {
    final position = pointerPosition.value ?? size.center(Offset.zero);

    return Alignment(
      position.dx / size.width * 2 - 1,
      position.dy / size.height * 2 - 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAnimationDisabled = MediaQuery.disableAnimationsOf(context);
    final borderRadius = BorderRadius.circular(16);

    return MouseRegion(
      onHover: (event) => movePointer(event.localPosition),
      onExit: (event) => removePointer(),
      child: Listener(
        onPointerDown: (event) => movePointer(event.localPosition),
        onPointerMove: (event) => movePointer(event.localPosition),
        onPointerUp: (event) => removePointer(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: borderRadius,
                border: Border.all(color: colorScheme.outline),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ValueListenableBuilder(
                      valueListenable: pointerPosition,
                      builder: (context, position, child) {
                        final isLit =
                            position != null && isAnimationDisabled == false;

                        return IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: isLit ? 1 : 0,
                            duration: widget.fadeDuration,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: borderRadius,
                                gradient: RadialGradient(
                                  center: lightCenterIn(constraints.biggest),
                                  radius: widget.lightRadius,
                                  colors: [
                                    colorScheme.primaryContainer,
                                    colorScheme.primaryContainer.withValues(
                                      alpha: 0,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  widget.child,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

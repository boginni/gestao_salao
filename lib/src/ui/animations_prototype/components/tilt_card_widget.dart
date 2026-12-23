import 'package:flutter/material.dart';

/// Leans [child] toward the pointer in 3D, and back when it leaves. Still
/// when animations are off.
class TiltCardWidget extends StatefulWidget {
  const TiltCardWidget({
    super.key,
    required this.child,
    this.maxAngleRadians = 0.14,
    this.perspective = 0.0015,
    this.easeDuration = const Duration(milliseconds: 180),
  });

  final Widget child;

  final double maxAngleRadians;

  /// How strongly the far edge shrinks; Flutter's usual 3D value.
  final double perspective;

  final Duration easeDuration;

  @override
  State<TiltCardWidget> createState() => _TiltCardWidgetState();
}

class _TiltCardWidgetState extends State<TiltCardWidget> {
  /// From -1 to 1 on each axis, zero being flat. Only moves the card, like
  /// an animation controller would.
  final tilt = ValueNotifier(Offset.zero);

  void tiltToward(Offset position, Size size) {
    tilt.value = Offset(
      (position.dx / size.width * 2 - 1).clamp(-1, 1),
      (position.dy / size.height * 2 - 1).clamp(-1, 1),
    );
  }

  void flatten() {
    tilt.value = Offset.zero;
  }

  @override
  void dispose() {
    tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAnimationDisabled = MediaQuery.disableAnimationsOf(context);

    if (isAnimationDisabled) {
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;

        return MouseRegion(
          onHover: (event) => tiltToward(event.localPosition, size),
          onExit: (event) => flatten(),
          child: Listener(
            onPointerMove: (event) => tiltToward(event.localPosition, size),
            onPointerUp: (event) => flatten(),
            child: ValueListenableBuilder(
              valueListenable: tilt,
              builder: (context, targetTilt, child) {
                return TweenAnimationBuilder<Offset>(
                  tween: Tween(begin: Offset.zero, end: targetTilt),
                  duration: widget.easeDuration,
                  curve: Curves.easeOut,
                  builder: (context, currentTilt, child) {
                    final transform = Matrix4.identity()
                      ..setEntry(3, 2, widget.perspective)
                      ..rotateX(-currentTilt.dy * widget.maxAngleRadians)
                      ..rotateY(currentTilt.dx * widget.maxAngleRadians);

                    return Transform(
                      alignment: Alignment.center,
                      transform: transform,
                      child: child,
                    );
                  },
                  child: child,
                );
              },
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

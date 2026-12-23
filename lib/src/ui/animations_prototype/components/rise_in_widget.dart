import 'package:flutter/widgets.dart';

/// Shows [child] rising from below its own edge as [progress] goes from 0
/// to 1. Clipped rather than faded, so text never shows at a lower opacity.
class RiseInWidget extends StatelessWidget {
  const RiseInWidget({
    super.key,
    required this.progress,
    required this.child,
  });

  final double progress;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: FractionalTranslation(
        translation: Offset(0, 1 - progress),
        child: child,
      ),
    );
  }
}

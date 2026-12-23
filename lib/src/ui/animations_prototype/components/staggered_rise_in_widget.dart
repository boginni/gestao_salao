import 'package:flutter/material.dart';

import 'rise_in_widget.dart';

/// Makes each of [children] rise in a little after the one before it, then
/// lets [arrange] lay them out, such as in a row of words or a column.
class StaggeredRiseInWidget extends StatefulWidget {
  const StaggeredRiseInWidget({
    super.key,
    required this.children,
    required this.arrange,
    this.stepDuration = const Duration(milliseconds: 70),
    this.riseDuration = const Duration(milliseconds: 420),
  });

  final List<Widget> children;

  final Widget Function(List<Widget> risingChildren) arrange;

  final Duration stepDuration;

  final Duration riseDuration;

  @override
  State<StaggeredRiseInWidget> createState() => _StaggeredRiseInWidgetState();
}

class _StaggeredRiseInWidgetState extends State<StaggeredRiseInWidget>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration:
        widget.stepDuration * widget.children.length + widget.riseDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
      return;
    }

    if (controller.isDismissed) {
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  double progressOf(int childIndex) {
    final totalMicroseconds = controller.duration?.inMicroseconds ?? 1;
    final startMicroseconds = widget.stepDuration.inMicroseconds * childIndex;
    final elapsedMicroseconds = controller.value * totalMicroseconds;
    final childProgress =
        (elapsedMicroseconds - startMicroseconds) /
        widget.riseDuration.inMicroseconds;

    return Curves.easeOutCubic.transform(childProgress.clamp(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final children = widget.children;

        return widget.arrange([
          for (var childIndex = 0; childIndex < children.length; childIndex++)
            RiseInWidget(
              progress: progressOf(childIndex),
              child: children[childIndex],
            ),
        ]);
      },
    );
  }
}

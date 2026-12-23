import 'package:flutter/material.dart';

/// Soft colours drifting slowly behind [child], for a page's header. Still
/// when animations are off.
class AuroraBackgroundWidget extends StatefulWidget {
  const AuroraBackgroundWidget({
    super.key,
    required this.child,
    this.driftDuration = const Duration(seconds: 9),
  });

  final Widget child;

  final Duration driftDuration;

  @override
  State<AuroraBackgroundWidget> createState() => _AuroraBackgroundWidgetState();
}

class _AuroraBackgroundWidgetState extends State<AuroraBackgroundWidget>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: widget.driftDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
      return;
    }

    controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final drift = Curves.easeInOut.transform(controller.value) * 2;

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment(-1 + drift, -1),
              end: Alignment(1 - drift, 1),
              colors: [
                colorScheme.primaryContainer,
                colorScheme.surfaceContainerHighest,
                colorScheme.tertiaryContainer,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

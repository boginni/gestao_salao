import 'package:flutter/material.dart';

/// A destination's content in one scroll, no wider than reads well.
class WorkspaceModuleScrollComponent extends StatelessWidget {
  const WorkspaceModuleScrollComponent({
    super.key,
    required this.child,
    this.maxWidth = 720,
  });

  final Widget child;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

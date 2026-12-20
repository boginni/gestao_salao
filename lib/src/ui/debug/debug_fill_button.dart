import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Shown only in debug builds; release builds leave it out entirely.
class DebugFillButton extends StatelessWidget {
  const DebugFillButton({
    super.key,
    required this.onFill,
  });

  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    if (kReleaseMode || kProfileMode) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: context.l10n.fill_with_random_values,
      icon: const Icon(Icons.auto_fix_high_outlined),
      onPressed: onFill,
    );
  }
}

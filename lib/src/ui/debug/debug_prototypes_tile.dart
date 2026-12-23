import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../prototypes/prototypes_route.dart';

/// Opens the Prototypes page from the Menu Drawer; only debug builds show it.
class DebugPrototypesTile extends StatelessWidget {
  const DebugPrototypesTile({super.key});

  @override
  Widget build(BuildContext context) {
    if (kReleaseMode || kProfileMode) {
      return const SizedBox.shrink();
    }

    return ListTile(
      shape: const StadiumBorder(),
      leading: const Icon(Icons.science_outlined),
      title: Text(context.l10n.prototypes),
      onTap: () => context.pushRoute(PrototypesRoute()),
    );
  }
}

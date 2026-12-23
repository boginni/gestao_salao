import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/prototype_enum.dart';
import '../extensions/prototype_enum_extensions.dart';

class PrototypeTile extends StatelessWidget {
  const PrototypeTile({
    super.key,
    required this.prototype,
    required this.onTap,
  });

  final PrototypeEnum prototype;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListTile(
      leading: Icon(prototype.icon),
      title: Text(prototype.titleIn(l10n)),
      subtitle: Text(prototype.explanationIn(l10n)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

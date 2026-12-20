import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspaceMemberAdditionFailureComponent extends StatelessWidget {
  const WorkspaceMemberAdditionFailureComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.this_page_address_is_not_valid,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

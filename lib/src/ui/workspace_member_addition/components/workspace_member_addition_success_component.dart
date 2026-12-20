import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_addition_entity.dart';

class WorkspaceMemberAdditionSuccessComponent extends StatelessWidget {
  const WorkspaceMemberAdditionSuccessComponent({
    super.key,
    required this.addition,
    required this.onBackToMembers,
  });

  final MemberAdditionEntity addition;

  final VoidCallback onBackToMembers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = addition.member.email;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const Icon(Icons.check_circle_outline, size: 48),
            Text(
              addition.hasCreatedAccount
                  ? l10n.we_created_an_account_for_x(email)
                  : l10n.x_was_added(email),
              textAlign: TextAlign.center,
            ),
            FilledButton(
              onPressed: onBackToMembers,
              child: Text(l10n.back_to_members),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceTile extends StatelessWidget {
  const WorkspaceTile({
    super.key,
    required this.workspace,
    required this.onTap,
  });

  final WorkspaceEntity workspace;

  final ValueChanged<WorkspaceEntity> onTap;

  @override
  Widget build(BuildContext context) {
    final hasAddress = workspace.address.isNotEmpty;

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.storefront_outlined),
        title: Text(workspace.name),
        subtitle: hasAddress ? Text(workspace.address) : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onTap(workspace),
      ),
    );
  }
}

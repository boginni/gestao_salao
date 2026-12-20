import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import 'workspace_tile.dart';

class WorkspacesSuccessComponent extends StatelessWidget {
  const WorkspacesSuccessComponent({
    super.key,
    required this.workspaces,
    required this.onOpenWorkspace,
    this.maxWidth = 640,
  });

  final List<WorkspaceEntity> workspaces;

  final ValueChanged<WorkspaceEntity> onOpenWorkspace;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: workspaces.length,
          separatorBuilder: (context, index) {
            return const SizedBox(height: 8);
          },
          itemBuilder: (context, index) {
            return WorkspaceTile(
              workspace: workspaces[index],
              onTap: onOpenWorkspace,
            );
          },
        ),
      ),
    );
  }
}

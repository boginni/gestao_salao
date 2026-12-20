import 'package:flutter/material.dart';

/// The admin module: the workspace, fiscal data and members sections, in one
/// scroll.
class WorkspaceAdminComponent extends StatelessWidget {
  const WorkspaceAdminComponent({
    super.key,
    required this.workspaceSection,
    required this.fiscalDataSection,
    required this.membersSection,
    this.maxWidth = 720,
  });

  final Widget workspaceSection;

  final Widget fiscalDataSection;

  final Widget membersSection;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: [
              workspaceSection,
              fiscalDataSection,
              membersSection,
            ],
          ),
        ),
      ),
    );
  }
}

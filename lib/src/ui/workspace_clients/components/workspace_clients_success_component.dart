import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/client_entity.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'clients_sheet_widget.dart';

class WorkspaceClientsSuccessComponent extends StatelessWidget {
  const WorkspaceClientsSuccessComponent({
    super.key,
    required this.clients,
    required this.onAdd,
    required this.onEdit,
    this.sheetPageMaxWidth = 1200,
  });

  final List<ClientEntity> clients;

  final VoidCallback onAdd;

  final ValueChanged<ClientEntity> onEdit;

  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.clients, style: theme.textTheme.titleLarge),
              ),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(l10n.add_client),
              ),
            ],
          ),
          ClientsSheetWidget(clients: clients, onOpen: onEdit),
        ],
      ),
    );
  }
}

import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/client_entity.dart';
import '../../../domain/logic/cpf_format.dart';

/// A tap on a client opens its form.
class ClientsSheetWidget extends StatelessWidget {
  const ClientsSheetWidget({
    super.key,
    required this.clients,
    required this.onOpen,
    this.cpfFormat = const CpfFormat(),
  });

  final List<ClientEntity> clients;

  final ValueChanged<ClientEntity> onOpen;

  final CpfFormat cpfFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.name, minWidth: 200, flex: 3),
        AppSheetColumnRecord(label: l10n.cpf, minWidth: 150, flex: 0),
        AppSheetColumnRecord(
          label: l10n.phone,
          minWidth: 150,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(
          label: l10n.email,
          minWidth: 200,
          flex: 2,
          hidingPriority: 2,
        ),
      ],
      rows: [
        for (final client in clients)
          AppSheetRowRecord(
            onTap: () => onOpen(client),
            cells: [
              Text(client.name),
              Text(
                client.cpf.isEmpty ? '' : cpfFormat.toDisplay(client.cpf),
              ),
              Text(client.phone),
              Text(client.email),
            ],
          ),
      ],
    );
  }
}

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/workspace_creation_store.dart';

class WorkspaceCreationFormComponent extends StatelessWidget {
  const WorkspaceCreationFormComponent({
    super.key,
    required this.store,
    required this.onCreate,
    this.maxWidth = 560,
  });

  final WorkspaceCreationStore store;

  final VoidCallback onCreate;

  final double maxWidth;

  String? validateName(String? name, AppLocalizations l10n) {
    final isNameEmpty = (name ?? '').trim().isEmpty;

    return isNameEmpty ? l10n.name_cannot_be_empty : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Form(
          key: store.formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: store.nameController,
                enabled: !store.isSaving,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.name),
                validator: (name) => validateName(name, l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: store.addressController,
                enabled: !store.isSaving,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => onCreate(),
                decoration: InputDecoration(labelText: l10n.address_optional),
              ),
              const SizedBox(height: 24),
              if (store.hasCreationFailed) ...[
                Text(
                  l10n.could_not_create_the_workspace,
                  style: TextStyle(color: colorScheme.error),
                ),
                const SizedBox(height: 16),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: store.isSaving ? null : onCreate,
                  child: Text(l10n.create),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

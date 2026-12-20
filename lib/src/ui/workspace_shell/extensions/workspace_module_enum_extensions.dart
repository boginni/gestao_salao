import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/workspace_module_enum.dart';

extension WorkspaceModuleEnumExtension on WorkspaceModuleEnum {
  String labelIn(AppLocalizations l10n) {
    return switch (this) {
      WorkspaceModuleEnum.dashboard => l10n.dashboard,
      WorkspaceModuleEnum.schedule => l10n.schedule,
      WorkspaceModuleEnum.clients => l10n.clients,
      WorkspaceModuleEnum.services => l10n.services,
      WorkspaceModuleEnum.products => l10n.products,
      WorkspaceModuleEnum.workers => l10n.workers,
      WorkspaceModuleEnum.financial => l10n.financial,
      WorkspaceModuleEnum.admin => l10n.admin,
      WorkspaceModuleEnum.account => l10n.account,
      WorkspaceModuleEnum.settings => l10n.settings,
    };
  }

  IconData get icon {
    return switch (this) {
      WorkspaceModuleEnum.dashboard => Icons.space_dashboard_outlined,
      WorkspaceModuleEnum.schedule => Icons.calendar_month_outlined,
      WorkspaceModuleEnum.clients => Icons.people_outline,
      WorkspaceModuleEnum.services => Icons.content_cut_outlined,
      WorkspaceModuleEnum.products => Icons.inventory_2_outlined,
      WorkspaceModuleEnum.workers => Icons.badge_outlined,
      WorkspaceModuleEnum.financial => Icons.receipt_long_outlined,
      WorkspaceModuleEnum.admin => Icons.admin_panel_settings_outlined,
      WorkspaceModuleEnum.account => Icons.person_outline,
      WorkspaceModuleEnum.settings => Icons.settings_outlined,
    };
  }

  IconData get selectedIcon {
    return switch (this) {
      WorkspaceModuleEnum.dashboard => Icons.space_dashboard,
      WorkspaceModuleEnum.schedule => Icons.calendar_month,
      WorkspaceModuleEnum.clients => Icons.people,
      WorkspaceModuleEnum.services => Icons.content_cut,
      WorkspaceModuleEnum.products => Icons.inventory_2,
      WorkspaceModuleEnum.workers => Icons.badge,
      WorkspaceModuleEnum.financial => Icons.receipt_long,
      WorkspaceModuleEnum.admin => Icons.admin_panel_settings,
      WorkspaceModuleEnum.account => Icons.person,
      WorkspaceModuleEnum.settings => Icons.settings,
    };
  }
}

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/workspace_module_enum.dart';
import '../entities/workspace_module_group_enum.dart';
import '../entities/workspace_module_section_enum.dart';

extension WorkspaceModuleEnumExtension on WorkspaceModuleEnum {
  WorkspaceModuleSectionEnum get section {
    return switch (this) {
      WorkspaceModuleEnum.dashboard ||
      WorkspaceModuleEnum.schedule ||
      WorkspaceModuleEnum.clients ||
      WorkspaceModuleEnum.services ||
      WorkspaceModuleEnum.products ||
      WorkspaceModuleEnum.priceTables ||
      WorkspaceModuleEnum.professionals => WorkspaceModuleSectionEnum.work,
      WorkspaceModuleEnum.financialRecords ||
      WorkspaceModuleEnum.invoices ||
      WorkspaceModuleEnum.stockMovements ||
      WorkspaceModuleEnum.admin => WorkspaceModuleSectionEnum.administration,
      WorkspaceModuleEnum.account ||
      WorkspaceModuleEnum.settings => WorkspaceModuleSectionEnum.personal,
    };
  }

  /// Null for a module that stands on its own in the Menu Drawer.
  WorkspaceModuleGroupEnum? get group {
    return switch (this) {
      WorkspaceModuleEnum.services ||
      WorkspaceModuleEnum.products ||
      WorkspaceModuleEnum.priceTables => WorkspaceModuleGroupEnum.catalog,
      WorkspaceModuleEnum.financialRecords ||
      WorkspaceModuleEnum.invoices ||
      WorkspaceModuleEnum.stockMovements => WorkspaceModuleGroupEnum.financial,
      _ => null,
    };
  }

  String labelIn(AppLocalizations l10n) {
    return switch (this) {
      WorkspaceModuleEnum.dashboard => l10n.dashboard,
      WorkspaceModuleEnum.schedule => l10n.schedule,
      WorkspaceModuleEnum.clients => l10n.clients,
      WorkspaceModuleEnum.services => l10n.services,
      WorkspaceModuleEnum.products => l10n.products,
      WorkspaceModuleEnum.priceTables => l10n.price_tables,
      WorkspaceModuleEnum.professionals => l10n.professionals,
      WorkspaceModuleEnum.financialRecords => l10n.money_in_and_out,
      WorkspaceModuleEnum.invoices => l10n.invoices,
      WorkspaceModuleEnum.stockMovements => l10n.stock_movements,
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
      WorkspaceModuleEnum.priceTables => Icons.sell_outlined,
      WorkspaceModuleEnum.professionals => Icons.badge_outlined,
      WorkspaceModuleEnum.financialRecords =>
        Icons.account_balance_wallet_outlined,
      WorkspaceModuleEnum.invoices => Icons.receipt_long_outlined,
      WorkspaceModuleEnum.stockMovements => Icons.swap_vert,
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
      WorkspaceModuleEnum.priceTables => Icons.sell,
      WorkspaceModuleEnum.professionals => Icons.badge,
      WorkspaceModuleEnum.financialRecords => Icons.account_balance_wallet,
      WorkspaceModuleEnum.invoices => Icons.receipt_long,
      WorkspaceModuleEnum.stockMovements => Icons.swap_vert,
      WorkspaceModuleEnum.admin => Icons.admin_panel_settings,
      WorkspaceModuleEnum.account => Icons.person,
      WorkspaceModuleEnum.settings => Icons.settings,
    };
  }
}

extension WorkspaceModuleGroupEnumExtension on WorkspaceModuleGroupEnum {
  String labelIn(AppLocalizations l10n) {
    return switch (this) {
      WorkspaceModuleGroupEnum.catalog => l10n.catalog,
      WorkspaceModuleGroupEnum.financial => l10n.financial,
    };
  }

  IconData get icon {
    return switch (this) {
      WorkspaceModuleGroupEnum.catalog => Icons.storefront_outlined,
      WorkspaceModuleGroupEnum.financial => Icons.payments_outlined,
    };
  }
}

import 'package:app_l10n/app_l10n.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';

extension CatalogItemKindEnumExtensions on CatalogItemKindEnum {
  String pluralName(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.services,
      CatalogItemKindEnum.product => l10n.products,
    };
  }

  String addLabel(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.add_service,
      CatalogItemKindEnum.product => l10n.add_product,
    };
  }

  String registerLabel(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.register_service,
      CatalogItemKindEnum.product => l10n.register_product,
    };
  }

  String editLabel(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.edit_service,
      CatalogItemKindEnum.product => l10n.edit_product,
    };
  }

  String noneRegisteredText(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.no_service_registered_yet,
      CatalogItemKindEnum.product => l10n.no_product_registered_yet,
    };
  }

  String couldNotLoadText(AppLocalizations l10n) {
    return switch (this) {
      CatalogItemKindEnum.service => l10n.could_not_load_the_services,
      CatalogItemKindEnum.product => l10n.could_not_load_the_products,
    };
  }
}

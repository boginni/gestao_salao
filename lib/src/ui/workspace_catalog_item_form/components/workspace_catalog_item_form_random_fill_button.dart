import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/logic/money_format.dart';
import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_catalog_item_form_store.dart';

class WorkspaceCatalogItemFormRandomFillButton extends StatelessWidget {
  const WorkspaceCatalogItemFormRandomFillButton({
    super.key,
    required this.store,
    this.moneyFormat = const MoneyFormat(),
  });

  final WorkspaceCatalogItemFormStore store;

  final MoneyFormat moneyFormat;

  void fill() {
    final synthesizer = RandomFieldValuesSynthesizer(Random());
    final isProduct = store.kind == CatalogItemKindEnum.product;

    store.nameController.text = isProduct
        ? synthesizer.productName()
        : synthesizer.serviceName();
    store.descriptionController.text = synthesizer.itemDescription();
    store.priceController.text = moneyFormat.toEditable(
      synthesizer.priceCents(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}

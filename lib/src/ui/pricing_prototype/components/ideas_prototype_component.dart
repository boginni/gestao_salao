import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'prototype_result_widget.dart';
import 'prototype_section_widget.dart';

class IdeasPrototypeComponent extends StatelessWidget {
  const IdeasPrototypeComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PrototypeSectionWidget(
      title: l10n.ideas_for_later,
      explanation: l10n.not_built_written_here_so_they_are_not_forgotten,
      children: [
        PrototypeResultWidget(
          result: l10n.usage_suggestions,
          meaning: l10n.knowing_the_service_an_ai_suggests_how_much_it_takes,
        ),
        PrototypeResultWidget(
          result: l10n.consistency_review,
          meaning: l10n.the_server_looks_for_records_that_do_not_add_up,
        ),
        PrototypeResultWidget(
          result: l10n.processing_unit,
          meaning: l10n.a_separate_computer_for_heavy_work_called_as_an_api,
        ),
        PrototypeResultWidget(
          result: l10n.price_tables_for_groups_of_clients,
          meaning: l10n.such_as_relatives_paying_the_minimum_price,
        ),
      ],
    );
  }
}

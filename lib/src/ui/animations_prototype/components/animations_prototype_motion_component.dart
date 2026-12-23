import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';
import '../records/example_session_row_record.dart';
import 'animation_prototype_section_widget.dart';
import 'moving_border_button_widget.dart';
import 'staggered_rise_in_widget.dart';

class AnimationsPrototypeMotionComponent extends StatelessWidget {
  const AnimationsPrototypeMotionComponent({
    super.key,
    this.moneyFormat = const MoneyFormat(),
  });

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final exampleRows = [
      ExampleSessionRowRecord(stateLabel: l10n.completed, cents: 18000),
      ExampleSessionRowRecord(stateLabel: l10n.ongoing, cents: 9500),
      ExampleSessionRowRecord(stateLabel: l10n.scheduled, cents: 24000),
      ExampleSessionRowRecord(stateLabel: l10n.scheduled, cents: 12000),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 48,
      children: [
        AnimationPrototypeSectionWidget(
          title: l10n.moving_border,
          explanation: l10n.a_light_runs_around_the_most_important_action,
          child: Center(
            child: MovingBorderButtonWidget(
              label: l10n.issue_invoice,
              onPressed: () {},
            ),
          ),
        ),
        AnimationPrototypeSectionWidget(
          title: l10n.words_rising_in,
          explanation: l10n.text_rises_in_word_by_word,
          child: StaggeredRiseInWidget(
            arrange: (risingWords) {
              return Wrap(spacing: 6, runSpacing: 4, children: risingWords);
            },
            children: [
              for (final word
                  in l10n
                      .welcome_back_your_first_session_starts_at_x('9:00')
                      .split(' '))
                Text(word, style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
        AnimationPrototypeSectionWidget(
          title: l10n.rows_one_after_another,
          explanation: l10n.the_rows_of_a_sheet_come_in_one_by_one,
          child: StaggeredRiseInWidget(
            arrange: (risingRows) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: risingRows,
              );
            },
            children: [
              for (final exampleRow in exampleRows)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(exampleRow.stateLabel)),
                        Text(moneyFormat.toDisplay(exampleRow.cents)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

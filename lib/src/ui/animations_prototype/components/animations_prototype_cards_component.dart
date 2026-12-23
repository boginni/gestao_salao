import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'animation_prototype_section_widget.dart';
import 'count_up_text_widget.dart';
import 'spotlight_card_widget.dart';
import 'tilt_card_widget.dart';

class AnimationsPrototypeCardsComponent extends StatelessWidget {
  const AnimationsPrototypeCardsComponent({
    super.key,
    this.exampleMoneyInCents = 184000,
  });

  final int exampleMoneyInCents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 48,
      children: [
        AnimationPrototypeSectionWidget(
          title: l10n.spotlight,
          explanation: l10n.a_soft_light_follows_the_pointer,
          child: SizedBox(
            height: 160,
            child: SpotlightCardWidget(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(Icons.storefront_outlined, color: colorScheme.primary),
                    Text(
                      l10n.move_the_pointer_over_this_card,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimationPrototypeSectionWidget(
          title: l10n.tilt_and_counting_up,
          explanation: l10n.the_card_leans_toward_the_pointer,
          child: Center(
            child: SizedBox(
              width: 320,
              height: 180,
              child: TiltCardWidget(
                child: Card.filled(
                  color: colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          l10n.money_in_today,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        CountUpTextWidget(
                          cents: exampleMoneyInCents,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

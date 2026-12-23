import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'animations_prototype_cards_component.dart';
import 'animations_prototype_motion_component.dart';
import 'aurora_background_widget.dart';
import 'staggered_rise_in_widget.dart';

/// Every effect, built again from the start each time it is played.
class AnimationsPrototypeEffectsComponent extends StatelessWidget {
  const AnimationsPrototypeEffectsComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 48,
      children: [
        AuroraBackgroundWidget(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                StaggeredRiseInWidget(
                  arrange: (risingWords) {
                    return Wrap(spacing: 10, children: risingWords);
                  },
                  children: [
                    for (final word in l10n.made_to_feel_good_to_use.split(' '))
                      Text(word, style: theme.textTheme.displaySmall),
                  ],
                ),
                Text(
                  l10n.each_effect_below_is_a_candidate_for_the_app,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        const AnimationsPrototypeCardsComponent(),
        const AnimationsPrototypeMotionComponent(),
      ],
    );
  }
}

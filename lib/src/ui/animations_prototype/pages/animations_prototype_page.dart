import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../components/animations_prototype_effects_component.dart';
import '../controllers/animations_prototype_controller.dart';

class AnimationsPrototypePage extends StatelessWidget {
  const AnimationsPrototypePage({
    super.key,
    required this.controller,
    this.maxWidth = 960,
  });

  final AnimationsPrototypeController controller;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final isMotionReducedByTheDevice = mediaQuery.disableAnimations;
        final isAnimationDisabled =
            isMotionReducedByTheDevice || store.isAnimationEnabled == false;

        return MediaQuery(
          data: mediaQuery.copyWith(disableAnimations: isAnimationDisabled),
          child: Scaffold(
            appBar: AppBar(
              title: Text(l10n.animations),
              actions: [
                IconButton(
                  tooltip: l10n.play_again,
                  icon: const Icon(Icons.replay_outlined),
                  onPressed: controller.playAgain,
                ),
              ],
            ),
            body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    SwitchListTile(
                      value: store.isAnimationEnabled,
                      title: Text(l10n.animations),
                      subtitle: Text(
                        l10n.when_off_everything_shows_its_final_look_at_once,
                      ),
                      onChanged: (isAnimationEnabled) =>
                          controller.changeAnimationEnabled(
                            isAnimationEnabled: isAnimationEnabled,
                          ),
                    ),
                    const SizedBox(height: 24),
                    AnimationsPrototypeEffectsComponent(
                      key: ValueKey(store.playCount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

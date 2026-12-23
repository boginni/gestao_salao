import 'animations_prototype_store.dart';

class AnimationsPrototypeController {
  const AnimationsPrototypeController({required this.store});

  final AnimationsPrototypeStore store;

  void changeAnimationEnabled({required bool isAnimationEnabled}) {
    store.isAnimationEnabled = isAnimationEnabled;
  }

  void playAgain() {
    store.playCount = store.playCount + 1;
  }
}

import 'package:flutter/foundation.dart';

/// Only for the animations prototype: whether its effects move, and how many
/// times they were played, so playing again starts them over.
class AnimationsPrototypeStore extends ChangeNotifier {
  bool _isAnimationEnabled = true;

  bool get isAnimationEnabled => _isAnimationEnabled;

  set isAnimationEnabled(bool value) {
    _isAnimationEnabled = value;
    notifyListeners();
  }

  int _playCount = 0;

  int get playCount => _playCount;

  set playCount(int value) {
    _playCount = value;
    notifyListeners();
  }
}

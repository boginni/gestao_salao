import 'package:flutter/material.dart';

import '../../../domain/logic/money_format.dart';

/// An amount of money that counts up from zero when it appears, or shows
/// at once when animations are off.
class CountUpTextWidget extends StatelessWidget {
  const CountUpTextWidget({
    super.key,
    required this.cents,
    this.style,
    this.moneyFormat = const MoneyFormat(),
    this.countDuration = const Duration(milliseconds: 1400),
  });

  final int cents;

  final TextStyle? style;

  final MoneyFormat moneyFormat;

  final Duration countDuration;

  @override
  Widget build(BuildContext context) {
    final isAnimationDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: cents.toDouble()),
      duration: isAnimationDisabled ? Duration.zero : countDuration,
      curve: Curves.easeOutCubic,
      builder: (context, shownCents, child) {
        return Text(moneyFormat.toDisplay(shownCents.round()), style: style);
      },
    );
  }
}

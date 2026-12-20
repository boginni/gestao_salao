import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

/// Two fields side by side from tablets up, one under the other on phones.
class FormFieldPairWidget extends StatelessWidget {
  const FormFieldPairWidget({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
    this.spacing = 16,
  });

  final Widget first;

  final Widget second;

  final int firstFlex;

  final int secondFlex;

  final double spacing;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutWidget(
      phone: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: spacing,
          children: [first, second],
        );
      },
      tablet: (context) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: spacing,
          children: [
            Expanded(flex: firstFlex, child: first),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}

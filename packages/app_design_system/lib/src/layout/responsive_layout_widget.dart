import 'package:flutter/widgets.dart';

import 'display_size_breakpoints_settings.dart';
import 'display_size_enum.dart';

/// Picks a builder by the width this widget is given, not the window's, so a
/// page inside a side menu lays itself out for the space it really has. A
/// missing builder falls back to the next smaller size.
class ResponsiveLayoutWidget extends StatelessWidget {
  const ResponsiveLayoutWidget({
    super.key,
    required this.phone,
    this.tablet,
    this.desktop,
    this.wide,
    this.ultraWide,
    this.breakpoints = const DisplaySizeBreakpointsSettings(),
  });

  final WidgetBuilder phone;

  final WidgetBuilder? tablet;

  final WidgetBuilder? desktop;

  final WidgetBuilder? wide;

  final WidgetBuilder? ultraWide;

  final DisplaySizeBreakpointsSettings breakpoints;

  WidgetBuilder builderFor(DisplaySizeEnum displaySize) {
    final tabletBuilder = tablet ?? phone;
    final desktopBuilder = desktop ?? tabletBuilder;
    final wideBuilder = wide ?? desktopBuilder;
    final ultraWideBuilder = ultraWide ?? wideBuilder;

    return switch (displaySize) {
      DisplaySizeEnum.phone => phone,
      DisplaySizeEnum.tablet => tabletBuilder,
      DisplaySizeEnum.desktop => desktopBuilder,
      DisplaySizeEnum.wide => wideBuilder,
      DisplaySizeEnum.ultraWide => ultraWideBuilder,
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final displaySize = breakpoints.displaySizeFor(constraints.maxWidth);
        final builder = builderFor(displaySize);

        return builder(context);
      },
    );
  }
}

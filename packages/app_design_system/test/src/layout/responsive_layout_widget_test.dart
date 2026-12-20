import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget buildLayoutAtWidth(double width, ResponsiveLayoutWidget layout) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: width,
        child: layout,
      ),
    ),
  );
}

ResponsiveLayoutWidget buildLayoutNamingEachSize() {
  return ResponsiveLayoutWidget(
    phone: (context) {
      return const Text('phone');
    },
    tablet: (context) {
      return const Text('tablet');
    },
    desktop: (context) {
      return const Text('desktop');
    },
    wide: (context) {
      return const Text('wide');
    },
    ultraWide: (context) {
      return const Text('ultraWide');
    },
  );
}

void main() {
  group('DisplaySizeBreakpointsSettings', () {
    const breakpoints = DisplaySizeBreakpointsSettings();

    test('given widths at each breakpoint '
        'when the display size is asked '
        'then each width starts its size', () {
      expect(breakpoints.displaySizeFor(599), DisplaySizeEnum.phone);
      expect(breakpoints.displaySizeFor(600), DisplaySizeEnum.tablet);
      expect(breakpoints.displaySizeFor(1024), DisplaySizeEnum.desktop);
      expect(breakpoints.displaySizeFor(1440), DisplaySizeEnum.wide);
      expect(breakpoints.displaySizeFor(1920), DisplaySizeEnum.ultraWide);
    });
  });

  group('ResponsiveLayoutWidget', () {
    testWidgets('given every builder '
        'when it is 1500 wide '
        'then it builds the wide one', (tester) async {
      tester.view.physicalSize = const Size(2000, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildLayoutAtWidth(1500, buildLayoutNamingEachSize()),
      );

      expect(find.text('wide'), findsOneWidget);
    });

    testWidgets('given only the phone and desktop builders '
        'when it is ultra wide '
        'then it falls back to the desktop one', (tester) async {
      tester.view.physicalSize = const Size(2400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildLayoutAtWidth(
          2000,
          ResponsiveLayoutWidget(
            phone: (context) {
              return const Text('phone');
            },
            desktop: (context) {
              return const Text('desktop');
            },
          ),
        ),
      );

      expect(find.text('desktop'), findsOneWidget);
    });
  });
}

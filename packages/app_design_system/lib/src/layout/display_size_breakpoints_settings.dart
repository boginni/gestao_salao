import 'display_size_enum.dart';

class DisplaySizeBreakpointsSettings {
  const DisplaySizeBreakpointsSettings({
    this.tabletMinWidth = 600,
    this.desktopMinWidth = 1024,
    this.wideMinWidth = 1440,
    this.ultraWideMinWidth = 1920,
  });

  final double tabletMinWidth;

  final double desktopMinWidth;

  final double wideMinWidth;

  final double ultraWideMinWidth;

  DisplaySizeEnum displaySizeFor(double width) {
    if (width >= ultraWideMinWidth) {
      return DisplaySizeEnum.ultraWide;
    }

    if (width >= wideMinWidth) {
      return DisplaySizeEnum.wide;
    }

    if (width >= desktopMinWidth) {
      return DisplaySizeEnum.desktop;
    }

    if (width >= tabletMinWidth) {
      return DisplaySizeEnum.tablet;
    }

    return DisplaySizeEnum.phone;
  }
}

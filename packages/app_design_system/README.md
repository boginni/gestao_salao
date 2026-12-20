## App Design System

- `AppThemeSettings`: the app's light and dark `ThemeData`, every color from the
  Material color scheme of one seed color. `test/src/theme` checks text contrast
  (4.5:1) and control edges (3:1) in both themes.
- `ResponsiveLayoutWidget`: one builder per size (phone, tablet, desktop, wide,
  ultra wide), picked by the width the widget is given. A missing builder falls
  back to the next smaller size. Breakpoints are defaults of
  `DisplaySizeBreakpointsSettings` (600, 1024, 1440, 1920).

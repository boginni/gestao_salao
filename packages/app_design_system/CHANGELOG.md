## Unreleased

- `AppSheetWidget` no longer sits in a card or scrolls sideways: it fills its width, hides columns by `AppSheetColumnRecord.hidingPriority` when they don't fit, and shrinks the rest. `horizontalScrollController` is gone.
- Added `AppSheetWidget`, `AppSheetColumnRecord`, `AppSheetRowRecord` and `AppSheetColumnWidthsLayout`: a spreadsheet-like list with a header row, aligned columns and tappable rows, scrolling sideways when the columns don't fit.
- Added `AppAvatarWidget` and `AvatarInitialsFormat`: a round avatar with a name's initials, or a picture over them.
- Added `AppThemeSettings`: light and dark `ThemeData` from a Material color scheme, with a contrast test.
- Added `ResponsiveLayoutWidget`, `DisplaySizeEnum` and `DisplaySizeBreakpointsSettings` (phone, tablet, desktop, wide, ultra wide).

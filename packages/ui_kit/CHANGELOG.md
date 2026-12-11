# Changelog

## 0.1.0

- Initial public API surface for `package:ui_kit`.
- Core engine: `UIKitApp`, `UIKitScope`, `UIKitConfig`, three rendering modes,
  theme tokens, capability inspect.
- Controls: Button, IconButton, Switch, Checkbox, Radio, Slider,
  SegmentedControl, Progress, ActivityIndicator, Badge, Chip.
- Input: TextField, SecureField.
- Presentation: Dialog, Alert, ActionSheet, Sheet/BottomSheet, Toast,
  Snackbar, Menu, Popover.
- Navigation: Scaffold, NavigationBar/AppBar, TabView/TabBar, Drawer,
  BackButton.
- Layout: SafeArea, Container, VStack/HStack/ZStack, ScrollView, List,
  Divider, Spacer, Surface.
- Collections: ListTile.
- Effects: Material, Blur, Glass (Flutter blur only — not system Liquid Glass).
- Automatic mode uses Cupertino on iOS/macOS and Material elsewhere.
- Custom mode honors authored styles without replacing branding.
- Native platform-view backends are scaffolded separately and not claimed yet.

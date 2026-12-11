# Contributing to UI_KIT

Thank you for contributing.

## Principles

1. One consistent Dart API.
2. Three rendering modes: `native`, `automatic`, `custom`.
3. Document the real renderer and fallback for every component.
4. Accessibility, privacy, and lifecycle are required — not optional.
5. Do not claim platform parity where it does not exist.
6. Keep system integrations in optional packages.

## Setup

```bash
dart pub get
dart run melos bootstrap
```

## Component checklist

Before landing a public component:

- [ ] API documentation
- [ ] Native path or explicit reason it is not native
- [ ] Automatic / adaptive path
- [ ] Custom path where composition makes sense
- [ ] State + callback correctness
- [ ] Lifecycle + disposal
- [ ] Accessibility
- [ ] Capability detection + fallback
- [ ] Unit / widget / integration tests
- [ ] Showcase example
- [ ] Platform support docs

## Package layout

Work in `packages/ui_kit` for the core API. Put platform code in
`ui_kit_ios`, `ui_kit_android`, etc. Put optional system integrations in
`ui_kit_media`, `ui_kit_maps`, and related packages.

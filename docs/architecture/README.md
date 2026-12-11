# Architecture

Hybrid rendering:

```text
Flutter Application
        │
     Dart API
        │
  UI_KIT Core Engine
        │
 Component Description
        │
  Renderer Resolver
        │
+--------+--------+
│        │        │
Native  Adaptive  Custom
```

See the full product spec in [UI_KIT_SPEC.md](../UI_KIT_SPEC.md).

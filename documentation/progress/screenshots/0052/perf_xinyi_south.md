# Performance capture – Xinyi South (WP-043)

Renderer: llvmpipe (LLVM 20.1.2, 256 bits) on Linux (Unknown), 1280x720. Population: budget 12.

| View | Frame ms (mean) | Frame ms (p95) | FPS | Draw calls | Objects | Primitives | Physics ms | Infected alive |
|---|---|---|---|---|---|---|---|---|
| Safehouse flat (start) | 594.3 | 662.2 | 2 | 1192 | 1497 | 1069828 | 5.30 | 12 |
| Lane A x Lane B | 544.1 | 591.6 | 2 | 1249 | 1414 | 1138191 | 4.17 | 12 |
| FamiWay interior | 549.6 | 581.1 | 2 | 1215 | 1522 | 1109992 | 4.26 | 12 |
| Xinyi Rd, facing Taipei 101 | 541.4 | 594.1 | 2 | 1131 | 1131 | 999808 | 4.05 | 12 |
| Alley C | 562.2 | 607.1 | 2 | 1252 | 1426 | 1154377 | 4.40 | 12 |
| Parking lot | 535.1 | 584.4 | 2 | 1167 | 1295 | 1123370 | 4.79 | 12 |
| Clinic (commercial 1F) | 538.0 | 585.7 | 2 | 699 | 970 | 903221 | 5.26 | 12 |

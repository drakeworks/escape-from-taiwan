# Performance capture – Xinyi South (WP-043)

Renderer: llvmpipe (LLVM 20.1.2, 256 bits) on Linux (Unknown), 1280x720. Population: budget 12.

| View | Frame ms (mean) | Frame ms (p95) | FPS | Draw calls | Objects | Primitives | Physics ms | Infected alive |
|---|---|---|---|---|---|---|---|---|
| Safehouse flat (start) | 673.1 | 799.7 | 1 | 1836 | 2141 | 1065933 | 5.84 | 12 |
| Lane A x Lane B | 644.8 | 734.0 | 2 | 2233 | 2398 | 1165480 | 5.36 | 12 |
| FamiWay interior | 680.1 | 762.9 | 1 | 1779 | 2086 | 1107528 | 5.54 | 12 |
| Xinyi Rd, facing Taipei 101 | 768.8 | 864.4 | 1 | 1524 | 1524 | 995512 | 6.80 | 12 |
| Alley C | 680.5 | 830.4 | 1 | 2207 | 2381 | 1156338 | 5.83 | 12 |
| Parking lot | 679.5 | 730.1 | 1 | 2146 | 2274 | 1139464 | 5.34 | 12 |
| Clinic (commercial 1F) | 592.4 | 653.9 | 2 | 676 | 947 | 888720 | 5.53 | 12 |

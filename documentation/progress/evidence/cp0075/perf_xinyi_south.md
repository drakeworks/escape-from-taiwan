# Performance capture – Xinyi South (WP-043)

Renderer: llvmpipe (LLVM 20.1.2, 256 bits) on Linux (Unknown), 1280x720. Population: budget 12.

| View | Frame ms (mean) | Frame ms (p95) | FPS | Draw calls | Objects | Primitives | Physics ms | Infected alive |
|---|---|---|---|---|---|---|---|---|
| Safehouse flat (start) | 754.0 | 864.6 | 1 | 1373 | 1696 | 1132786 | 7.38 | 12 |
| Lane A x Lane B | 721.2 | 820.5 | 1 | 1424 | 1613 | 1194173 | 7.71 | 12 |
| FamiWay interior | 692.5 | 833.5 | 1 | 1351 | 1670 | 1139081 | 6.05 | 12 |
| Xinyi Rd, facing Taipei 101 | 664.8 | 800.6 | 2 | 1133 | 1143 | 998832 | 6.31 | 12 |
| Alley C | 669.7 | 725.2 | 1 | 1393 | 1591 | 1189188 | 6.24 | 12 |
| Parking lot | 662.6 | 708.0 | 2 | 1333 | 1477 | 1180498 | 6.13 | 12 |
| Clinic (commercial 1F) | 640.4 | 837.0 | 2 | 710 | 981 | 903890 | 7.33 | 12 |

# Performance capture (WP-095)

2026-12-23T07:35:57, llvmpipe (LLVM 20.1.2, 256 bits). 8 frames a view. Software rendering on a VM gives counts, not times (D-164).

| Region | View | Load s | Draw calls | Primitives | Objects | Nodes | Static MB | Frame ms | Physics ms | AI ms (infected) | Over budget |
|---|---|---|---|---|---|---|---|---|---|---|---|
| taipei | XinyiSouthSafehouse | 17.9 | 1731 | 1681542 | 1876 | 13231 | 342.5 | 1848.87 | 10.19 | 5.72 (12) |  |
| taipei | EastPlaza |  | 2091 | 1492176 | 2685 | 13222 | 342.7 | 2397.14 | 5.88 | 2.78 (1) | draw_calls 2091 > 2000 |
| taipei | WestXinyiRd |  | 2071 | 1753858 | 2646 | 13219 | 342.8 | 2268.10 | 4.49 | 0.34 (0) | draw_calls 2071 > 2000 |
| taipei | EastFreeway |  | 1623 | 1300362 | 2190 | 13219 | 342.8 | 2310.79 | 5.35 | 1.13 (0) |  |
| taipei | KeelungRdNorth |  | 1443 | 1137282 | 2045 | 13219 | 343.0 | 1851.64 | 4.77 | 1.15 (0) |  |
| taipei | Xinyi South: Lane A x Lane B |  | 1922 | 1502931 | 2214 | 13217 | 343.3 | 1877.63 | 7.66 | 1.41 (11) |  |
| taipei | Xinyi South: FamiWay interior |  | 1951 | 1562160 | 2597 | 13218 | 343.7 | 1895.49 | 6.30 | 1.25 (12) |  |
| taipei | Xinyi Rd, facing Taipei 101 |  | 1275 | 1353587 | 1325 | 13218 | 343.8 | 2048.32 | 6.71 | 1.76 (12) |  |

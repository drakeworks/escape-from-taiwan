# Performance capture (WP-095)

2026-12-23T07:50:39, llvmpipe (LLVM 20.1.2, 256 bits). 8 frames a view. Software rendering on a VM gives counts, not times (D-164).

| Region | View | Load s | Draw calls | Primitives | Objects | Nodes | Static MB | Frame ms | Physics ms | AI ms (infected) | Over budget |
|---|---|---|---|---|---|---|---|---|---|---|---|
| taipei | XinyiSouthSafehouse | 23.0 | 1728 | 1891062 | 1873 | 13232 | 335.9 | 2327.69 | 5.66 | 1.35 (12) |  |
| taipei | EastPlaza |  | 2098 | 1705205 | 2692 | 13223 | 336.1 | 2641.75 | 5.84 | 2.81 (1) | draw_calls 2098 > 2000 |
| taipei | WestXinyiRd |  | 2093 | 2179106 | 2668 | 13220 | 336.2 | 2456.09 | 4.08 | 1.22 (0) | draw_calls 2093 > 2000, primitives 2179106 > 2000000 |
| taipei | EastFreeway |  | 1637 | 1729308 | 2204 | 13220 | 336.2 | 2292.88 | 4.60 | 0.94 (0) |  |
| taipei | KeelungRdNorth |  | 1456 | 1546688 | 2058 | 13220 | 336.4 | 2237.16 | 4.40 | 1.33 (0) |  |
| taipei | Xinyi South: Lane A x Lane B |  | 1934 | 1830618 | 2226 | 13220 | 336.7 | 2172.24 | 6.81 | 0.42 (10) |  |
| taipei | Xinyi South: FamiWay interior |  | 1964 | 1819540 | 2610 | 13218 | 337.0 | 3403.85 | 5.71 | 0.43 (12) |  |
| taipei | Xinyi Rd, facing Taipei 101 |  | 1282 | 1519991 | 1332 | 13218 | 343.7 | 3619.42 | 6.19 | 1.14 (12) |  |

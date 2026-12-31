# Performance capture (WP-095)

2026-12-17T15:37:40, llvmpipe (LLVM 20.1.2, 256 bits). 8 frames a view. Software rendering on a VM gives counts, not times (D-164).

| Region | View | Load s | Draw calls | Primitives | Objects | Nodes | Static MB | Frame ms | Physics ms | AI ms (infected) | Over budget |
|---|---|---|---|---|---|---|---|---|---|---|---|
| taipei | XinyiSouthSafehouse | 10.8 | 1637 | 1636486 | 1781 | 12450 | 315.0 | 1169.75 | 5.84 | 1.75 (12) |  |
| taipei | EastPlaza |  | 1974 | 1481048 | 2580 | 12447 | 315.0 | 1388.56 | 4.61 | 0.92 (2) |  |
| taipei | WestXinyiRd |  | 1917 | 1725231 | 2492 | 12447 | 315.2 | 1313.99 | 3.70 | 1.05 (0) |  |
| taipei | EastFreeway |  | 1436 | 1273168 | 2009 | 12447 | 315.2 | 1333.67 | 3.83 | 0.26 (0) |  |
| taipei | KeelungRdNorth |  | 1240 | 1098888 | 1854 | 12447 | 315.4 | 1160.12 | 4.04 | 1.22 (0) |  |
| taipei | Xinyi South: Lane A x Lane B |  | 1850 | 1486981 | 2142 | 12447 | 315.7 | 1131.10 | 5.13 | 0.20 (11) |  |
| taipei | Xinyi South: FamiWay interior |  | 1822 | 1516550 | 2480 | 12448 | 315.7 | 1069.55 | 5.83 | 1.61 (12) |  |
| taipei | Xinyi Rd, facing Taipei 101 |  | 1264 | 1334473 | 1314 | 12448 | 315.8 | 1037.24 | 5.24 | 0.23 (12) |  |

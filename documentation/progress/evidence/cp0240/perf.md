# Performance capture (WP-095)

2026-12-23T12:48:45, llvmpipe (LLVM 20.1.2, 256 bits). 8 frames a view. Software rendering on a VM gives counts, not times (D-164).

| Region | View | Load s | Draw calls | Primitives | Objects | Nodes | Static MB | Frame ms | Physics ms | AI ms (infected) | Over budget |
|---|---|---|---|---|---|---|---|---|---|---|---|
| taipei | XinyiSouthSafehouse | 16.9 | 1674 | 1930452 | 1783 | 13230 | 337.5 | 2139.56 | 5.90 | 0.00 (12) |  |
| taipei | EastPlaza |  | 1127 | 1439586 | 1415 | 13221 | 343.9 | 2372.71 | 4.68 | 1.71 (1) |  |
| taipei | WestXinyiRd |  | 1603 | 1718875 | 1878 | 13218 | 344.1 | 1910.37 | 3.59 | 0.88 (0) |  |
| taipei | EastFreeway |  | 1096 | 1265204 | 1357 | 13218 | 344.1 | 1994.93 | 3.74 | 0.99 (0) |  |
| taipei | KeelungRdNorth |  | 1019 | 1090302 | 1315 | 13218 | 344.3 | 1858.90 | 3.97 | 0.95 (0) |  |
| taipei | Xinyi South: Lane A x Lane B |  | 1872 | 1605452 | 2162 | 13218 | 344.6 | 1963.13 | 5.05 | 0.88 (11) |  |
| taipei | Xinyi South: FamiWay interior |  | 1677 | 1549271 | 2295 | 13218 | 345.1 | 1694.56 | 4.88 | 0.82 (12) |  |
| taipei | Xinyi Rd, facing Taipei 101 |  | 951 | 1342769 | 1001 | 13218 | 345.2 | 1752.78 | 4.95 | 1.08 (12) |  |

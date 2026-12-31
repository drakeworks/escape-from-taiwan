# Performance capture – Taipei 101 (WP-051)

Renderer: llvmpipe (LLVM 20.1.2, 256 bits) (Unknown), 1280x720. Floors stream on a worker thread.

| View | Frame ms (mean) | Frame ms (p95) | Draw calls | Objects | Primitives | Longest floor step on the main thread (ms) | Floors loaded |
|---|---|---|---|---|---|---|---|
| Lobby 1F | 784.8 | 898.9 | 1866 | 1866 | 1305341 | 1.9 | 12 |
| Office 20F | 683.8 | 782.4 | 1559 | 1559 | 1096354 | 1.1 | 3 |
| Sky lobby 35F | 576.0 | 695.0 | 850 | 850 | 725214 | 1.1 | 3 |
| Observatory 89F | 545.3 | 671.3 | 413 | 413 | 623622 | 1.2 | 3 |
| Mall 1F, west shop row | 731.3 | 864.2 | 819 | 819 | 1254520 | 1.9 | 12 |

# Performance capture – Taipei 101 (WP-051)

Renderer: llvmpipe (LLVM 20.1.2, 256 bits) (Unknown), 1280x720. Floors stream on a worker thread.

| View | Frame ms (mean) | Frame ms (p95) | Draw calls | Objects | Primitives | Longest floor step on the main thread (ms) | Floors loaded |
|---|---|---|---|---|---|---|---|
| Lobby 1F | 822.5 | 901.7 | 2118 | 2118 | 1363056 | 3.3 | 12 |
| Office 20F | 717.1 | 806.7 | 1559 | 1559 | 1096350 | 1.4 | 3 |
| Sky lobby 35F | 605.9 | 758.9 | 850 | 850 | 725132 | 1.2 | 3 |
| Observatory 89F | 551.9 | 595.0 | 413 | 413 | 623411 | 1.1 | 3 |
| Mall 1F, west shop row | 758.9 | 801.7 | 819 | 819 | 1254323 | 2.0 | 12 |

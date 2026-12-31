// WP-221: the two slow steps of the people's builder: triangles to texels, and how much sky a point sees. gcc -O3 -march=native -ffast-math -shared -fPIC -fopenmp fast.c -o fast.so
#include <math.h>
#include <stdlib.h>
#include <string.h>
typedef float f;
void raster(int n, const f *uv, int W, int H, int *tri, f *b, int pad) {
  for (int i = 0; i < W * H; i++) tri[i] = -1;
  for (int t = 0; t < n; t++) {
    const f *p = uv + t * 6; f x0 = p[0], y0 = p[1], x1 = p[2], y1 = p[3], x2 = p[4], y2 = p[5], A = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
    if (fabsf(A) < 1e-9f) continue;
    int ax = floorf(fminf(x0, fminf(x1, x2)) - .5f), bx = ceilf(fmaxf(x0, fmaxf(x1, x2)) + .5f), ay = floorf(fminf(y0, fminf(y1, y2)) - .5f), by = ceilf(fmaxf(y0, fmaxf(y1, y2)) + .5f);
    if (ax < 0) ax = 0; if (ay < 0) ay = 0; if (bx >= W) bx = W - 1; if (by >= H) by = H - 1;
    for (int y = ay; y <= by; y++) for (int x = ax; x <= bx; x++) {
      f X = x + .5f, Y = y + .5f, v = ((X - x0) * (y2 - y0) - (x2 - x0) * (Y - y0)) / A, w = ((x1 - x0) * (Y - y0) - (X - x0) * (y1 - y0)) / A;
      if (v < -1e-4f || w < -1e-4f || v + w > 1.0001f) continue;
      int i = y * W + x; tri[i] = t; b[2 * i] = v; b[2 * i + 1] = w; } }
  int *nx = malloc(sizeof(int) * W * H);   // the edges carried outwards
  for (int k = 0; k < pad; k++) {
    memcpy(nx, tri, sizeof(int) * W * H);
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { int i = y * W + x; if (tri[i] != -1) continue;
      static const int dx[8] = {1, -1, 0, 0, 1, 1, -1, -1}, dy[8] = {0, 0, 1, -1, 1, -1, 1, -1};
      for (int d = 0; d < 8; d++) { int X = x + dx[d], Y = y + dy[d]; if (X < 0 || Y < 0 || X >= W || Y >= H) continue; int j = Y * W + X; if (tri[j] < 0) continue; nx[i] = tri[j]; b[2 * i] = b[2 * j]; b[2 * i + 1] = b[2 * j + 1]; break; } }
    memcpy(tri, nx, sizeof(int) * W * H); }
  free(nx);
}
typedef struct { f lo[3], hi[3]; int l, r, s, n; } Node;
static Node *N; static int nn; static const f *T; static int *I; static f *C;
static int cmpax; static int cmp(const void *a, const void *b) { f d = C[*(int *)a * 3 + cmpax] - C[*(int *)b * 3 + cmpax]; return d < 0 ? -1 : d > 0; }
static int build(int s, int n) {
  int me = nn++; Node *o = &N[me]; for (int k = 0; k < 3; k++) { o->lo[k] = 1e9; o->hi[k] = -1e9; }
  for (int i = s; i < s + n; i++) for (int c = 0; c < 3; c++) for (int k = 0; k < 3; k++) { f x = T[I[i] * 9 + c * 3 + k]; if (x < o->lo[k]) o->lo[k] = x; if (x > o->hi[k]) o->hi[k] = x; }
  o->s = s; o->n = n; o->l = -1; if (n <= 4) return me;
  int a = 0; for (int k = 1; k < 3; k++) if (o->hi[k] - o->lo[k] > o->hi[a] - o->lo[a]) a = k;
  cmpax = a; qsort(I + s, n, sizeof(int), cmp); int l = build(s, n / 2), r = build(s + n / 2, n - n / 2); N[me].l = l; N[me].r = r; return me;
}
static f hit(const f *o, const f *d, f tm) {   // the nearest distance, or tm
  f iv[3] = {1 / d[0], 1 / d[1], 1 / d[2]}; int st[64], sp = 0; st[sp++] = 0; f best = tm;
  while (sp) { Node *q = &N[st[--sp]]; f a = 0, b = best; for (int k = 0; k < 3; k++) { f u = (q->lo[k] - o[k]) * iv[k], v = (q->hi[k] - o[k]) * iv[k]; if (u > v) { f w = u; u = v; v = w; } if (u > a) a = u; if (v < b) b = v; } if (a > b) continue;
    if (q->l >= 0) { st[sp++] = q->l; st[sp++] = q->r; continue; }
    for (int i = q->s; i < q->s + q->n; i++) { const f *t = T + I[i] * 9; f e1[3], e2[3], p[3], s[3], c[3]; for (int k = 0; k < 3; k++) { e1[k] = t[3 + k] - t[k]; e2[k] = t[6 + k] - t[k]; s[k] = o[k] - t[k]; }
      p[0] = d[1] * e2[2] - d[2] * e2[1]; p[1] = d[2] * e2[0] - d[0] * e2[2]; p[2] = d[0] * e2[1] - d[1] * e2[0]; f D = e1[0] * p[0] + e1[1] * p[1] + e1[2] * p[2]; if (fabsf(D) < 1e-12f) continue; f u = (s[0] * p[0] + s[1] * p[1] + s[2] * p[2]) / D; if (u < 0 || u > 1) continue;
      c[0] = s[1] * e1[2] - s[2] * e1[1]; c[1] = s[2] * e1[0] - s[0] * e1[2]; c[2] = s[0] * e1[1] - s[1] * e1[0]; f v = (d[0] * c[0] + d[1] * c[1] + d[2] * c[2]) / D; if (v < 0 || u + v > 1) continue; f h = (e2[0] * c[0] + e2[1] * c[1] + e2[2] * c[2]) / D; if (h > 1e-5f && h < best) best = h; } }
  return best;
}
void ao(int nt, const f *tris, int np, const f *P, const f *Q, int rays, f far, f start, f *out) {
  T = tris; N = malloc(sizeof(Node) * nt * 2 + 64); I = malloc(sizeof(int) * nt); C = malloc(sizeof(f) * nt * 3); nn = 0;
  for (int i = 0; i < nt; i++) { I[i] = i; for (int k = 0; k < 3; k++) C[i * 3 + k] = (T[i * 9 + k] + T[i * 9 + 3 + k] + T[i * 9 + 6 + k]) / 3; }
  build(0, nt);
  #pragma omp parallel for schedule(dynamic, 256)
  for (int i = 0; i < np; i++) { const f *n = Q + i * 3; f a[3] = {fabsf(n[0]) > .8f ? 0 : 1, fabsf(n[0]) > .8f ? 1 : 0, 0}, u[3], v[3]; u[0] = n[1] * a[2] - n[2] * a[1]; u[1] = n[2] * a[0] - n[0] * a[2]; u[2] = n[0] * a[1] - n[1] * a[0]; f l = 1 / sqrtf(u[0] * u[0] + u[1] * u[1] + u[2] * u[2] + 1e-12f); for (int k = 0; k < 3; k++) u[k] *= l;
    v[0] = n[1] * u[2] - n[2] * u[1]; v[1] = n[2] * u[0] - n[0] * u[2]; v[2] = n[0] * u[1] - n[1] * u[0]; f sum = 0, r0 = fmodf(i * .61803399f, 1), r1 = fmodf(i * .7548777f, 1); f o[3] = {P[i * 3] + n[0] * start, P[i * 3 + 1] + n[1] * start, P[i * 3 + 2] + n[2] * start};
    for (int j = 0; j < rays; j++) { f z = fmodf((j + .5f) / rays + r0, 1), ph = 6.2831853f * fmodf(j * .61803399f + r1, 1), s = sqrtf(z), c = sqrtf(1 - z), d[3]; for (int k = 0; k < 3; k++) d[k] = u[k] * s * cosf(ph) + v[k] * s * sinf(ph) + n[k] * c + 1e-7f; f h = hit(o, d, far); sum += h / far; }
    out[i] = sum / rays; }
  free(N); free(I); free(C);
}

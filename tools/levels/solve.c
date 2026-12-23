// Platforming solver: same body, gravity, speeds and jump as scripts/player.gd (Tigey/Ellie). Finds every standing spot.
// Build: gcc -O2 -shared -fPIC -o /tmp/solve.so solve.c -lm
#include <stdlib.h>
#include <string.h>
#include <math.h>
#define T 16.f
#define BH 20.f   // standing height
#define LH 10.f   // crawling height
enum {EMPTY, SOLID, ONEWAY, SPIKE, BOUNCE};
static int W, H; static const unsigned char *g; static float SX0, SY0, SX1, SY1; static int stone, THROW = 1, CRAWL = 1;
void flags(int t, int c) { THROW = t; CRAWL = c; }
static int cell(int x, int y) { if (x < 0 || x >= W) return SOLID; if (y >= H) return EMPTY; if (y < 0) return g[x] == SOLID ? SOLID : EMPTY;   /* walls that touch the top go on forever */ return g[y*W+x]; }
static int solidbox(float x0, float y0, float x1, float y1) {
  for (int cy = (int)floorf(y0/T); cy <= (int)floorf((y1-.001f)/T); cy++) for (int cx = (int)floorf(x0/T); cx <= (int)floorf((x1-.001f)/T); cx++) if (cell(cx, cy) == SOLID) return 1;
  return stone && x1 > SX0 && x0 < SX1 && y1 > SY0+.01f && y0 < SY1;
}
static int spike(float x, float y) { for (int cx = (int)floorf((x-5)/T); cx <= (int)floorf((x+4.99f)/T); cx++) { int cy = (int)floorf((y-.01f)/T); if (cell(cx, cy) == SPIKE && y > cy*T+8 && x+5 > cx*T+2 && x-5 < cx*T+14) return 1; } return 0; }
// is there ground directly under the feet? returns 0 none, 1 ground, 2 bouncer
static int ground(float x, float y) {
  int cy = (int)floorf((y+.5f)/T), r = 0; if (fabsf(y-cy*T) < .6f) for (int cx = (int)floorf((x-5)/T); cx <= (int)floorf((x+4.99f)/T); cx++) { int c = cell(cx, cy); if (c == SOLID || c == ONEWAY) r = r ? r : 1; if (c == BOUNCE) r = 2; }
  if (!r && stone && fabsf(y-SY0) < .6f && x+5 > SX0 && x-5 < SX1) r = 1; return r;
}
typedef struct {float x, y; int from, act; } Node;
static int *id; static Node *N; static int nn, cap; static int *E, ne, ecap;
static int key(float x, float y) { int kx = (int)floorf(x/2.f), ky = (int)floorf((y+.5f)/4.f); if (ky < 0 || ky >= H*4 || kx < 0 || kx >= W*8) return -1; return ky*W*8+kx; }
static int node(float x, float y, int from, int act) { int k = key(x, y); if (k < 0) return -1; if (id[k] < 0) { if (nn == cap) N = realloc(N, (cap *= 2)*sizeof(Node)); N[nn] = (Node){x, y, from, act}; id[k] = nn++; } return id[k]; }
static void edge(int a, int b) { if (ne+2 > ecap) E = realloc(E, (ecap *= 2)*sizeof(int)); E[ne++] = a; E[ne++] = b; }
// act = dir1+1 | (hold short?1:0)<<2 | switchIndex<<3 | (dir2+1)<<6 | kind<<8 (0 jump, 1 walk/fall/crawl, 2 bounce, 3 buddy throw: bit 2 = high) | (v0+1)<<10
static const int SW[] = {999, 8, 16, 24, 32};
static int sim(float *px, float *py, int low, int act, unsigned char *seen) {
  int d1 = (act&3)-1, sh = act>>2&1, sw = SW[act>>3&7], d2 = (act>>6&3)-1, kind = act>>8&3, v0 = (act>>10&3)-1; float x = *px, y = *py, vx = v0*66.f, vy = kind == 0 ? -255.f : kind == 2 ? -400.f : 0, dt = 1/60.f; int held = kind == 0; float h = low ? LH : BH;
  for (int f = 0; f < 400; f++) {
    int d = f < sw ? d1 : d2; if (f) vy = fminf(vy+720*dt, 260); if (held && sh && f == 7) { if (vy < 0) vy *= .45f; held = 0; }
    if (h < BH && !solidbox(x-5, y-BH, x+5, y-.05f)) h = BH;
    float tg = d*66.f, a = (d ? 520 : 260)*dt; if (kind == 1 && f < 1) a = 700*dt; vx = vx < tg ? fminf(vx+a, tg) : fmaxf(vx-a, tg);
    float nx = x+vx*dt; if (solidbox(nx-5, y-h, nx+5, y-.05f)) { vx = 0; nx = x; } x = nx;
    float ny = y+vy*dt; if (vy < 0) { if (solidbox(x-5, ny-h, x+5, y-1)) { ny = y; vy = 0; } }
    else { int hit = 0; float top = 0; for (int cy = (int)floorf(y/T); cy <= (int)floorf(ny/T); cy++) { float ty = cy*T; if (ty < y-.05f || ty > ny+.01f) continue; for (int cx = (int)floorf((x-5)/T); cx <= (int)floorf((x+4.99f)/T); cx++) { int c = cell(cx, cy); if (c == SOLID || c == ONEWAY || c == BOUNCE) { hit = 1; top = ty; } } if (hit) break; }
      if (stone && x+5 > SX0 && x-5 < SX1 && SY0 >= y-.05f && SY0 <= ny+.01f && (!hit || SY0 < top)) { hit = 1; top = SY0; }
      if (hit) { *px = x; *py = top; return spike(x, top) ? 0 : 1; } }
    y = ny; if (seen) { int cx = (int)floorf(x/T), c1 = (int)floorf((y-7)/T); for (int q = -1; q <= 1; q++) { int cc = (int)floorf((x+q*5)/T); for (int r = 0; r < 2; r++) { int cy = (int)floorf((y-1-r*13)/T); if (cc >= 0 && cc < W && cy >= 0 && cy < H) seen[cy*W+cc] = 1; } } (void)cx; (void)c1; }
    if (spike(x, y) || y > H*T+16) return 0;
  }
  return 0;
}
// the buddy: thrown from the top of the head at constant speed, same body as the hero (scripts/buddy.gd)
static int toss(float *px, float *py, int d, int high) {
  float x = *px, y = *py-BH, vx = d*(high ? 34.f : 95.f), vy = high ? -385.f : -360.f, dt = 1/60.f; if (solidbox(x-5, y-BH, x+5, y)) return 0;
  for (int f = 0; f < 180; f++) {
    vy = fminf(vy+720*dt, 260); float nx = x+vx*dt, ny = y+vy*dt; if (!solidbox(nx-5, y-BH, nx+5, y-.05f)) x = nx;
    if (vy < 0) { if (solidbox(x-5, ny-BH, x+5, y-1)) { ny = y; vy = 0; } }
    else for (int cy = (int)floorf(y/T); cy <= (int)floorf(ny/T); cy++) { float ty = cy*T; if (ty < y-.05f || ty > ny+.01f) continue; for (int cx = (int)floorf((x-5)/T); cx <= (int)floorf((x+4.99f)/T); cx++) { int c = cell(cx, cy); if (c == SOLID || c == ONEWAY || c == BOUNCE) { *px = x; *py = ty; return !spike(x, ty); } } }
    y = ny; if (y > H*T+16) return 0;
  }
  return 0;
}
// returns node count; out arrays: nodes (x,y,from,act), reach-goal flags computed by the caller from edges
int solve(int w, int h, const unsigned char *grid, float sx, float sy, int st, float stx, float sty, unsigned char *seen, float *ox, float *oy, int *ofrom, int *oact, int maxn, int *oe, int maxe, int *nedge) {
  W = w; H = h; g = grid; stone = st; SX0 = stx-14; SX1 = stx+14; SY0 = sty-24; SY1 = sty; nn = ne = 0; cap = 4096; ecap = 65536; N = malloc(cap*sizeof(Node)); E = malloc(ecap*sizeof(int)); int kk = w*8*h*4; id = malloc(kk*sizeof(int)); memset(id, -1, kk*sizeof(int)); memset(seen, 0, w*h);
  node(sx, sy, -1, 0);
  for (int i = 0; i < nn; i++) {
    float x = N[i].x, y = N[i].y; int gr = ground(x, y); for (int q = -5; q <= 5; q += 5) { int cc = (int)floorf((x+q*.99f)/T), cy = (int)floorf((y-3)/T); if (cc >= 0 && cc < w && cy >= 0 && cy < h) { seen[cy*w+cc] = 1; cy = (int)floorf((y-14)/T); if (cy >= 0 && cell(cc, cy) != SOLID) seen[cy*w+cc] = 1; } }
    int low = solidbox(x-5, y-BH, x+5, y-.05f);
    if (gr != 2) for (int d = -1; d <= 1; d += 2) {    // walk
      float nx = x+d*4; if (!solidbox(nx-5, y-(CRAWL ? LH : BH), nx+5, y-.05f) && !spike(nx, y)) { if (ground(nx, y)) { int b = node(nx, y, i, (d+1)|1<<8); if (b >= 0) edge(i, b); }
        else for (int s = 0; s < 5; s++) for (int d2 = -1; d2 <= 1; d2++) { if (!s && d2) continue; int act = (d+1)|s<<3|(d2+1)<<6|1<<8|(d+1)<<10; float X = nx, Yy = y; if (sim(&X, &Yy, low, act, seen)) { int b = node(X, Yy, i, act); if (b >= 0) edge(i, b); } } }
    }
    if (low) continue;      // crawling: no jumps, no throws
    if (THROW && gr == 1) for (int d = -1; d <= 1; d += 2) for (int hi = 0; hi < 2; hi++) { float X = x, Yy = y; if (toss(&X, &Yy, d, hi)) { int b = node(X, Yy, i, (d+1)|hi<<2|3<<8); if (b >= 0) edge(i, b); } }
    for (int d = -1; d <= 1; d++) for (int sh = 0; sh < (gr == 2 ? 1 : 2); sh++) for (int s = 0; s < 5; s++) for (int d2 = -1; d2 <= 1; d2++) for (int v = 0; v < 2; v++) {
      if ((!s && d2) || d2 == d && s || (v && !d)) continue; int act = (d+1)|sh<<2|s<<3|(d2+1)<<6|(gr == 2 ? 2 : 0)<<8|((v ? d : 0)+1)<<10; float X = x, Yy = y; if (sim(&X, &Yy, 0, act, seen)) { int b = node(X, Yy, i, act); if (b >= 0) edge(i, b); } }
  }
  int n = nn < maxn ? nn : maxn; for (int i = 0; i < n; i++) { ox[i] = N[i].x; oy[i] = N[i].y; ofrom[i] = N[i].from; oact[i] = N[i].act; }
  *nedge = ne/2 < maxe ? ne/2 : maxe; memcpy(oe, E, *nedge*2*sizeof(int)); free(N); free(E); free(id); return nn;
}

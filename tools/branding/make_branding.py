#!/usr/bin/env python3
"""WP-148 (D-214): the game's own icon, boot splash and empty save-slot picture, in place of COGITO's.

Original, project-owned artwork drawn with cairo: the island of Taiwan (a simplified outline from 35 coastal
points), pale on a night-blue tile, with an infection-red glow over the north (Taipei) and a white
dashed route leaving the north-east coast (Keelung) out to sea, ending in an arrowhead: the escape.

    python3 tools/branding/make_branding.py      (writes game/assets/branding/*.png)
"""
import math
import os
import cairocffi as cairo

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "assets", "branding")

# Coastline, clockwise from Cape Fugui (longitude, latitude).
COAST = [(121.54, 25.30), (121.63, 25.22), (121.74, 25.14), (121.90, 25.08), (122.00, 25.00), (121.88, 24.85),
         (121.82, 24.70), (121.86, 24.58), (121.78, 24.35), (121.62, 24.00), (121.52, 23.70), (121.45, 23.40),
         (121.35, 23.10), (121.15, 22.75), (120.98, 22.55), (120.90, 22.30), (120.88, 22.05), (120.84, 21.90),
         (120.72, 21.94), (120.70, 22.10), (120.60, 22.35), (120.45, 22.47), (120.28, 22.62), (120.18, 22.85),
         (120.10, 23.05), (120.13, 23.35), (120.20, 23.60), (120.30, 23.90), (120.40, 24.10), (120.55, 24.35),
         (120.70, 24.55), (120.92, 24.83), (121.05, 25.03), (121.25, 25.12), (121.41, 25.18)]
NIGHT = (0.055, 0.09, 0.13)
NIGHT2 = (0.10, 0.17, 0.22)
LAND = (0.90, 0.88, 0.82)
RED = (0.86, 0.16, 0.13)
TEAL = (0.29, 0.75, 0.68)
TAIPEI = (121.52, 25.04)
KEELUNG = (121.74, 25.14)


def island(cx, cy, height):
    """The coastline as points centred on (cx, cy), [height] pixels from north to south (lat-corrected)."""
    lon0 = sum(p[0] for p in COAST) / len(COAST)
    lat0 = (25.30 + 21.90) / 2
    k = height / (25.30 - 21.90)
    sx = math.cos(math.radians(lat0))
    return lambda p: (cx + (p[0] - lon0) * sx * k, cy - (p[1] - lat0) * k)


def smooth_path(ctx, pts):
    """A closed Catmull-Rom curve through [pts] (so the coast is not a polygon)."""
    n = len(pts)
    ctx.move_to(*pts[0])
    for i in range(n):
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[(i + 1) % n], pts[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        ctx.curve_to(c1[0], c1[1], c2[0], c2[1], p2[0], p2[1])
    ctx.close_path()


def rounded_rect(ctx, x, y, w, h, r):
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()


def mark(ctx, cx, cy, h, route=True):
    """The island with Taipei's red glow and the escape route; [h] is the island's height."""
    to = island(cx, cy, h)
    pts = [to(p) for p in COAST]
    # Shadow, then land.
    ctx.save()
    ctx.translate(h * 0.012, h * 0.018)
    smooth_path(ctx, pts)
    ctx.set_source_rgba(0, 0, 0, 0.35)
    ctx.fill()
    ctx.restore()
    smooth_path(ctx, pts)
    ctx.set_source_rgb(*LAND)
    ctx.fill_preserve()
    # The outbreak: a red glow over Taipei, clipped to the land.
    ctx.save()
    ctx.clip()
    tx, ty = to(TAIPEI)
    g = cairo.RadialGradient(tx, ty, 0, tx, ty, h * 0.36)
    g.add_color_stop_rgba(0, RED[0], RED[1], RED[2], 0.95)
    g.add_color_stop_rgba(0.45, RED[0], RED[1], RED[2], 0.55)
    g.add_color_stop_rgba(1, RED[0], RED[1], RED[2], 0.0)
    ctx.set_source(g)
    ctx.paint()
    ctx.restore()
    # The coast's edge.
    smooth_path(ctx, pts)
    ctx.set_source_rgba(1, 1, 1, 0.55)
    ctx.set_line_width(max(1.0, h * 0.008))
    ctx.stroke()
    if not route:
        return
    # The route: from Keelung out to the north-east, dashed, ending in an arrowhead.
    kx, ky = to(KEELUNG)
    ex, ey = kx + h * 0.30, ky - h * 0.20
    c1 = (kx + h * 0.05, ky - h * 0.12)
    c2 = (ex - h * 0.14, ey + h * 0.03)
    ctx.set_source_rgb(1, 1, 1)
    ctx.set_line_width(h * 0.022)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_dash([h * 0.035, h * 0.03])
    ctx.move_to(kx, ky)
    ctx.curve_to(c1[0], c1[1], c2[0], c2[1], ex - h * 0.04, ey + h * 0.012)
    ctx.stroke()
    ctx.set_dash([])
    ang = math.atan2(ey - c2[1], ex - c2[0])
    s = h * 0.075
    ctx.move_to(ex + math.cos(ang) * s * 0.55, ey + math.sin(ang) * s * 0.55)
    ctx.line_to(ex + math.cos(ang + 2.4) * s, ey + math.sin(ang + 2.4) * s)
    ctx.line_to(ex + math.cos(ang - 2.4) * s, ey + math.sin(ang - 2.4) * s)
    ctx.close_path()
    ctx.fill()
    # The start: a small ring at Keelung.
    ctx.arc(kx, ky, h * 0.018, 0, 2 * math.pi)
    ctx.set_source_rgb(*TEAL)
    ctx.fill()


def background(ctx, w, h):
    g = cairo.LinearGradient(0, 0, 0, h)
    g.add_color_stop_rgb(0, *NIGHT2)
    g.add_color_stop_rgb(1, *NIGHT)
    ctx.set_source(g)


def icon(size=1024):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surf)
    m = size * 0.04
    rounded_rect(ctx, m, m, size - 2 * m, size - 2 * m, size * 0.2)
    background(ctx, size, size)
    ctx.fill_preserve()
    ctx.set_source_rgba(1, 1, 1, 0.08)
    ctx.set_line_width(size * 0.01)
    ctx.stroke()
    mark(ctx, size * 0.44, size * 0.57, size * 0.66)
    return surf


def text(ctx, s, x, y, size, rgb, weight=cairo.FONT_WEIGHT_BOLD, spacing=0.0, centre=True):
    ctx.select_font_face("Montserrat", cairo.FONT_SLANT_NORMAL, weight)
    ctx.set_font_size(size)
    widths = [ctx.text_extents(ch)[4] for ch in s]
    total = sum(widths) + spacing * (len(s) - 1)
    cx = x - total / 2 if centre else x
    ctx.set_source_rgb(*rgb)
    for ch, w in zip(s, widths):
        ctx.move_to(cx, y)
        ctx.show_text(ch)
        cx += w + spacing


def splash(w=1280, h=720):
    surf = cairo.ImageSurface(cairo.FORMAT_RGB24, w, h)
    ctx = cairo.Context(surf)
    ctx.rectangle(0, 0, w, h)
    background(ctx, w, h)
    ctx.fill()
    mark(ctx, w * 0.5, h * 0.40, h * 0.50)
    text(ctx, "ESCAPE FROM TAIWAN", w * 0.5, h * 0.79, h * 0.068, LAND, spacing=h * 0.008)
    ctx.rectangle(w * 0.5 - h * 0.09, h * 0.83, h * 0.18, max(2, h * 0.004))
    ctx.set_source_rgb(*RED)
    ctx.fill()
    return surf


def slot(size=256):
    """The empty save slot's picture: the island alone, dim, on transparency."""
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surf)
    ctx.push_group()
    mark(ctx, size * 0.5, size * 0.5, size * 0.86, route=False)
    ctx.pop_group_to_source()
    ctx.paint_with_alpha(0.55)
    return surf


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, surf in (("eft_icon.png", icon()), ("eft_splash.png", splash()), ("eft_slot_empty.png", slot())):
        path = os.path.join(OUT, name)
        surf.write_to_png(path)
        print("wrote", os.path.relpath(path, ROOT), surf.get_width(), "x", surf.get_height())


if __name__ == "__main__":
    main()

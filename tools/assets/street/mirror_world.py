#!/usr/bin/env python3
"""WP-219 (KI-069): what the mirrors show. Six pictures round a mirror (tools/qa/shots/mirror_panorama.gd: +x -x +y -y +z -z, 90 degrees each) become one
all-round picture; assets/street/mirror_street.webp (Lane A's corner: by day above, by night below) and mirror_room.webp (a small tiled bathroom).
The part shader (assets/street/part.gdshader) looks them up by the way the light comes back. Usage: mirror_world.py <folder of the pictures>"""
import os, sys, cv2, numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
FACES = [((1, 0, 0), (0, 1, 0)), ((-1, 0, 0), (0, 1, 0)), ((0, 1, 0), (0, 0, -1)), ((0, -1, 0), (0, 0, -1)), ((0, 0, 1), (0, 1, 0)), ((0, 0, -1), (0, 1, 0))]


def round_(folder, tag, w):
    """Longitude atan2(x, -z) from left to right, latitude from the zenith down."""
    h = w // 2; v, u = np.mgrid[0:h, 0:w].astype(np.float32); lon = (u + .5) / w * 2 * np.pi - np.pi; lat = np.pi / 2 - (v + .5) / h * np.pi
    d = np.stack([np.cos(lat) * np.sin(lon), np.sin(lat), -np.cos(lat) * np.cos(lon)], -1); out = np.zeros((h, w, 3), np.uint8); best = np.full((h, w), -2., np.float32)
    for k, (f, up) in enumerate(FACES):
        f, up = np.array(f, np.float32), np.array(up, np.float32); right = np.cross(f, up); z = d @ f; img = cv2.imread(os.path.join(folder, "%s_%d.png" % (tag, k))); s = img.shape[0]
        x = (d @ right) / np.maximum(z, 1e-4); y = (d @ up) / np.maximum(z, 1e-4); face = cv2.remap(img, ((x * .5 + .5) * s - .5).astype(np.float32), ((.5 - y * .5) * s - .5).astype(np.float32), cv2.INTER_AREA, borderMode=cv2.BORDER_REPLICATE)
        m = z > best; out[m] = face[m]; best[m] = z[m]
    return out


if __name__ == "__main__":
    f = sys.argv[1]; day, night, room = round_(f, "day", 1024), round_(f, "night", 1024), round_(f, "room", 512)
    day = np.clip(day.astype(np.float32) * 1.18, 0, 255).astype(np.uint8)
    cv2.imwrite(os.path.join(ROOT, "assets/street/mirror_street.webp"), np.vstack([day, night]), [cv2.IMWRITE_WEBP_QUALITY, 88]); cv2.imwrite(os.path.join(ROOT, "assets/street/mirror_room.webp"), room, [cv2.IMWRITE_WEBP_QUALITY, 88])

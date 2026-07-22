"""Process icon PNGs: rembg subject cutout, with fallbacks for profile/help/alerts."""
from __future__ import annotations

import io
import math
import os
import shutil
from collections import deque

from PIL import Image

try:
    from rembg import remove as rembg_remove

    HAS_REMBG = True
except ImportError:
    HAS_REMBG = False
    rembg_remove = None  # type: ignore[misc, assignment]

ICON_PATHS = [
    r"C:\ethio_alert\apps\mobile\assets\icons\map.png",
    r"C:\ethio_alert\apps\mobile\assets\icons\profile.png",
    r"C:\ethio_alert\apps\mobile\assets\icons\help.png",
    r"C:\ethio_alert\apps\mobile\assets\icons\alerts.png",
]
ADMIN_DIR = r"C:\ethio_alert\apps\admin\public\icons"

ALPHA_CROP_THRESH = 10
PADDING_PX = 10
CORNER_DIST_THRESH = 28.0
CORNER_HARD_MAX_DIST = 35.0


def idx(w: int, x: int, y: int) -> int:
    return y * w + x


def channel_spread(r: int, g: int, b: int) -> int:
    return max(r, g, b) - min(r, g, b)


def is_near_white_or_neutral_gray(r: int, g: int, b: int) -> bool:
    m = min(r, g, b)
    return m >= 230 and channel_spread(r, g, b) <= 8


def is_near_black(r: int, g: int, b: int) -> bool:
    return max(r, g, b) <= 25


def is_edge_flood_seed(r: int, g: int, b: int) -> bool:
    if is_near_white_or_neutral_gray(r, g, b):
        return True
    return is_near_black(r, g, b)


def is_soft_shadow_gray(r: int, g: int, b: int) -> bool:
    if channel_spread(r, g, b) > 28:
        return False
    lum = (r + g + b) / 3.0
    return 55 <= lum <= 235


def is_baked_checkerboard_bg(r: int, g: int, b: int) -> bool:
    m = min(r, g, b)
    if channel_spread(r, g, b) > 15:
        return False
    return 170 <= m <= 245 and m < 252


def is_red_icon(r: int, g: int, b: int) -> bool:
    return r > 140 and r > g + 30 and r > b + 30


def is_near_white(r: int, g: int, b: int) -> bool:
    return min(r, g, b) >= 230 and channel_spread(r, g, b) <= 12


def rgb_distance(r1: int, g1: int, b1: int, r2: int, g2: int, b2: int) -> float:
    return math.sqrt((r1 - r2) ** 2 + (g1 - g2) ** 2 + (b1 - b2) ** 2)


def pixel_saturation(r: int, g: int, b: int) -> float:
    mx = max(r, g, b) / 255.0
    mn = min(r, g, b) / 255.0
    if mx <= 1e-6:
        return 0.0
    return (mx - mn) / mx


def pixel_luminance(r: int, g: int, b: int) -> float:
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0


def sample_corner_rgb(img: Image.Image) -> tuple[int, int, int]:
    px = img.load()
    w, h = img.size
    corners = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]
    rs = [px[x, y][0] for x, y in corners]
    gs = [px[x, y][1] for x, y in corners]
    bs = [px[x, y][2] for x, y in corners]
    return int(sum(rs) / 4), int(sum(gs) / 4), int(sum(bs) / 4)


def flood_edge_background(img: Image.Image, include_soft_shadow: bool = True) -> None:
    w, h = img.size
    px = img.load()
    bg = bytearray(w * h)
    q: deque[tuple[int, int]] = deque()

    def try_seed(x: int, y: int) -> None:
        i = idx(w, x, y)
        if bg[i]:
            return
        r, g, b, _a = px[x, y]
        if is_edge_flood_seed(r, g, b):
            bg[i] = 1
            q.append((x, y))

    for x in range(w):
        try_seed(x, 0)
        try_seed(x, h - 1)
    for y in range(h):
        try_seed(0, y)
        try_seed(w - 1, y)

    def matches_bg_pixel(r: int, g: int, b: int) -> bool:
        if is_edge_flood_seed(r, g, b):
            return True
        if include_soft_shadow and is_soft_shadow_gray(r, g, b):
            return True
        return False

    while q:
        x, y = q.popleft()
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if nx < 0 or ny < 0 or nx >= w or ny >= h:
                continue
            i = idx(w, nx, ny)
            if bg[i]:
                continue
            r, g, b, _a = px[nx, ny]
            if matches_bg_pixel(r, g, b):
                bg[i] = 1
                q.append((nx, ny))

    for y in range(h):
        for x in range(w):
            if bg[idx(w, x, y)]:
                px[x, y] = (0, 0, 0, 0)


def process_profile_checkerboard(img: Image.Image) -> None:
    w, h = img.size
    px = img.load()
    red = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            r, g, b, _a = px[x, y]
            if is_red_icon(r, g, b):
                red[idx(w, x, y)] = 1

    keep = bytearray(red)
    for y in range(h):
        for x in range(w):
            if not red[idx(w, x, y)]:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if nx < 0 or ny < 0 or nx >= w or ny >= h:
                    continue
                i = idx(w, nx, ny)
                if keep[i]:
                    continue
                r, g, b, _a = px[nx, ny]
                if is_near_white(r, g, b) or is_red_icon(r, g, b):
                    keep[i] = 1

    for y in range(h):
        for x in range(w):
            if keep[idx(w, x, y)]:
                continue
            px[x, y] = (0, 0, 0, 0)


def corner_connected_background_clear(img: Image.Image) -> None:
    """Clear only border-connected background-like pixels (help/alerts fallback)."""
    w, h = img.size
    px = img.load()
    cr, cg, cb = sample_corner_rgb(img)
    candidate = bytearray(w * h)

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            dist = rgb_distance(r, g, b, cr, cg, cb)
            if dist >= CORNER_HARD_MAX_DIST:
                continue
            if dist < CORNER_DIST_THRESH and (
                pixel_saturation(r, g, b) < 0.12 or pixel_luminance(r, g, b) > 0.92
            ):
                candidate[idx(w, x, y)] = 1

    visited = bytearray(w * h)
    q: deque[tuple[int, int]] = deque()

    def on_border(x: int, y: int) -> bool:
        return x == 0 or y == 0 or x == w - 1 or y == h - 1

    for x in range(w):
        for y in (0, h - 1):
            if candidate[idx(w, x, y)] and not visited[idx(w, x, y)]:
                visited[idx(w, x, y)] = 1
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if candidate[idx(w, x, y)] and not visited[idx(w, x, y)]:
                visited[idx(w, x, y)] = 1
                q.append((x, y))

    components: list[set[int]] = []
    while q:
        comp: set[int] = set()
        cq: deque[tuple[int, int]] = deque()
        sx, sy = q.popleft()
        cq.append((sx, sy))
        comp.add(idx(w, sx, sy))
        while cq:
            x, y = cq.popleft()
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if nx < 0 or ny < 0 or nx >= w or ny >= h:
                    continue
                i = idx(w, nx, ny)
                if not candidate[i] or i in comp:
                    continue
                comp.add(i)
                cq.append((nx, ny))
        components.append(comp)
        q = deque(
            (x, y)
            for y in range(h)
            for x in range(w)
            if candidate[idx(w, x, y)]
            and not visited[idx(w, x, y)]
            and on_border(x, y)
        )
        for x, y in list(q):
            visited[idx(w, x, y)] = 1

    if not components:
        return

    largest = max(components, key=len)
    for i in largest:
        x = i % w
        y = i // w
        px[x, y] = (0, 0, 0, 0)


def rembg_cutout(path: str) -> Image.Image | None:
    if not HAS_REMBG:
        return None
    with open(path, "rb") as f:
        data = f.read()
    try:
        out_bytes = rembg_remove(data)
    except Exception:
        return None
    return Image.open(io.BytesIO(out_bytes)).convert("RGBA")


def mostly_checkerboard_opaque(img: Image.Image) -> bool:
    op = opaque_count(img)
    if op <= 500:
        return False
    cb = checkerboard_like_count(img)
    return (cb / op) > 0.35


def rembg_failed(img: Image.Image) -> bool:
    op = opaque_count(img)
    if op < 800:
        return True
    return mostly_checkerboard_opaque(img)


def content_bbox(img: Image.Image, alpha_thresh: int = ALPHA_CROP_THRESH):
    w, h = img.size
    px = img.load()
    min_x, min_y = w, h
    max_x, max_y = -1, -1
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > alpha_thresh:
                min_x = min(min_x, x)
                min_y = min(min_y, y)
                max_x = max(max_x, x)
                max_y = max(max_y, y)
    if max_x < 0:
        return None
    return (min_x, min_y, max_x + 1, max_y + 1)


def crop_with_padding(img: Image.Image, padding: int = PADDING_PX) -> Image.Image:
    box = content_bbox(img)
    if box is None:
        return img
    min_x, min_y, max_x, max_y = box
    w, h = img.size
    left = max(0, min_x - padding)
    top = max(0, min_y - padding)
    right = min(w, max_x + padding)
    bottom = min(h, max_y + padding)
    return img.crop((left, top, right, bottom))


def process_icon(path: str) -> str:
    name = os.path.basename(path).lower()
    method = "unknown"

    if HAS_REMBG:
        cut = rembg_cutout(path)
        if cut is not None and not rembg_failed(cut):
            if name == "profile.png" and mostly_checkerboard_opaque(cut):
                img = Image.open(path).convert("RGBA")
                process_profile_checkerboard(img)
                method = "profile_red_fallback"
            else:
                img = cut
                method = "rembg"
        else:
            img = Image.open(path).convert("RGBA")
            if name == "profile.png":
                process_profile_checkerboard(img)
                method = "profile_red_fallback"
            elif name in ("help.png", "alerts.png"):
                corner_connected_background_clear(img)
                method = "corner_connected_fallback"
            else:
                flood_edge_background(img, include_soft_shadow=True)
                method = "edge_flood_fallback"
    else:
        img = Image.open(path).convert("RGBA")
        if name == "profile.png":
            process_profile_checkerboard(img)
            method = "profile_red_fallback"
        elif name in ("help.png", "alerts.png"):
            corner_connected_background_clear(img)
            method = "corner_connected_fallback"
        else:
            flood_edge_background(img, include_soft_shadow=True)
            method = "edge_flood_fallback"

    out = crop_with_padding(img)
    out.save(path, format="PNG", optimize=True)
    return method


def opaque_count(img: Image.Image) -> int:
    px = img.load()
    w, h = img.size
    return sum(1 for y in range(h) for x in range(w) if px[x, y][3] > ALPHA_CROP_THRESH)


def checkerboard_like_count(img: Image.Image) -> int:
    px = img.load()
    w, h = img.size
    n = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a > ALPHA_CROP_THRESH and is_baked_checkerboard_bg(r, g, b):
                n += 1
    return n


def verify_icon(path: str) -> dict:
    img = Image.open(path).convert("RGBA")
    w, h = img.size
    px = img.load()
    corners = {
        "tl": px[0, 0],
        "tr": px[w - 1, 0],
        "bl": px[0, h - 1],
        "br": px[w - 1, h - 1],
    }
    assert px[0, 0][3] == 0, f"{path}: top-left not transparent"
    assert px[w - 1, 0][3] == 0, f"{path}: top-right not transparent"
    assert px[0, h - 1][3] == 0, f"{path}: bottom-left not transparent"
    assert px[w - 1, h - 1][3] == 0, f"{path}: bottom-right not transparent"
    op = opaque_count(img)
    cb = checkerboard_like_count(img)
    mostly_cb = op > 500 and (cb / op) > 0.35
    return {
        "path": path,
        "size": (w, h),
        "corners": corners,
        "opaque_pixels": op,
        "checkerboard_opaque": cb,
        "mostly_checkerboard": mostly_cb,
    }


def main() -> int:
    os.makedirs(ADMIN_DIR, exist_ok=True)
    if not HAS_REMBG:
        print("WARN: rembg not installed; using fallback methods only")
    failed = False
    for path in ICON_PATHS:
        if not os.path.isfile(path):
            print(f"FAIL missing: {path}")
            failed = True
            continue
        try:
            method = process_icon(path)
            dest = os.path.join(ADMIN_DIR, os.path.basename(path))
            shutil.copy2(path, dest)
            print(f"processed {os.path.basename(path)} via {method}")
        except Exception as exc:
            print(f"FAIL process {path}: {exc}")
            failed = True

    print("--- Verification ---")
    for path in ICON_PATHS:
        if not os.path.isfile(path):
            continue
        try:
            info = verify_icon(path)
            name = os.path.basename(path)
            w, h = info["size"]
            corners_a = [info["corners"][k][3] for k in ("tl", "tr", "bl", "br")]
            cb_ok = "OK" if not info["mostly_checkerboard"] else "WARN checkerboard-like"
            print(
                f"{name}: {w}x{h} corner_alpha={corners_a} opaque_pixels={info['opaque_pixels']} "
                f"checkerboard_opaque={info['checkerboard_opaque']} {cb_ok}"
            )
            if name == "help.png" and info["opaque_pixels"] < 10000:
                print(f"WARN {name}: opaque count low ({info['opaque_pixels']}), subject may be damaged")
            if name == "alerts.png" and info["opaque_pixels"] < 5000:
                print(f"WARN {name}: opaque count very low ({info['opaque_pixels']})")
        except AssertionError as exc:
            print(f"ASSERT FAIL {path}: {exc}")
            failed = True
        except Exception as exc:
            print(f"VERIFY FAIL {path}: {exc}")
            failed = True

    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())

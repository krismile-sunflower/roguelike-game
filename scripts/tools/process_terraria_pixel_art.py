"""Quantize and slice the 6 flat 16-bit Terraria AI art sheets into assets/art/side/.

Strictly preserves authentic retro pixel art:
- BOX downsampling into low-res pixel dimensions (16x16 tiles, 28x32 hero, 320x180 skies)
- Binary alpha (no blurry anti-aliased edges)
- Flat MEDIANCUT color quantization with dither=NONE
- NEAREST transforms and upscaling for contact sheet + scene preview QA
"""

from __future__ import annotations

import math
from collections import deque
from pathlib import Path
from typing import Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance

ART_SRC = Path(
    r"C:\Users\89221\.gemini\antigravity\brain\cbab49ba-124d-4cd6-a399-5036b29d309d"
)
SCRATCH_DIR = ART_SRC / "scratch"
PROJECT_DIR = Path(r"D:\learning\game\roguelike-game")
SIDE_DIR = PROJECT_DIR / "assets" / "art" / "side"

BG_DIR = SIDE_DIR / "bg"
TILES_DIR = SIDE_DIR / "tiles"
ACTORS_DIR = SIDE_DIR / "actors"
WEAPONS_DIR = SIDE_DIR / "weapons"
UI_DIR = SIDE_DIR / "ui"

SRC_BG_FOREST = ART_SRC / "terraria_bg_forest_1798510832966.jpg"
SRC_BG_UNDERGROUND = ART_SRC / "terraria_bg_underground_1798510905292.jpg"
SRC_BG_UNDERWORLD = ART_SRC / "terraria_bg_underworld_1798511010743.jpg"
SRC_TILES_PROPS = ART_SRC / "terraria_tiles_props_1798511061385.jpg"
SRC_ACTORS_WEAPONS = ART_SRC / "terraria_actors_weapons_1798511110828.jpg"
SRC_UI_KIT = ART_SRC / "terraria_ui_kit_1798511181496.jpg"

SRC_EMBER_HERO = ART_SRC / "ember_hero_sheet_1798512572530.jpg"
SRC_SIDE_ACTORS = ART_SRC / "side_actors_hero_enemies_1798475593311.jpg"
SRC_SIDE_BOSSES = ART_SRC / "side_bosses_weapons_1798475624714.jpg"

OVERVIEW_OUT = Path(
    r"C:\Users\89221\.gemini\antigravity\brain\f6b883bf-af5c-440b-a399-5036b29d309d\emberwell_v2_art_overview.png"
)

SRC_GREEK_BOSSES = ART_SRC / "greek_bosses_1_1798516114103.jpg"
SRC_ACTORS_V2 = ART_SRC / "actors_2d_v2_1797341567020.jpg"
SRC_PROPS_V2 = ART_SRC / "props_2d_v2_1797341606556.jpg"

GREEK_SHEET_OUT = Path(
    r"C:\Users\89221\.gemini\antigravity\brain\f6b883bf-af5c-440b-a399-5036b29d309d\greek_expansion_contact_sheet.png"
)

DARK_INK = (18, 14, 30, 255)  # #120e1e crisp 16-bit dark outline

BOX = Image.Resampling.BOX
NEAREST = Image.Resampling.NEAREST


def ensure_dirs() -> None:
    for d in (BG_DIR, TILES_DIR, ACTORS_DIR, WEAPONS_DIR, UI_DIR, SCRATCH_DIR):
        d.mkdir(parents=True, exist_ok=True)


def split_grid_cell(sheet: Image.Image, cols: int, rows: int, col: int, row: int) -> Image.Image:
    w, h = sheet.size
    cw = w / cols
    ch = h / rows
    return sheet.crop((int(round(col * cw)), int(round(row * ch)), int(round((col + 1) * cw)), int(round((row + 1) * ch)))).convert("RGBA")


def remove_white_bg_bfs(
    img: Image.Image,
    min_rgb: int = 216,
    max_sat: int = 30,
    bright_cut: int = 240,
    clear_enclosed_pure_white: bool = False,
    enclosed_thresh: int = 246,
) -> Image.Image:
    """Border-seeded BFS removing flat white background without eating interior whites."""
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    h, w, _ = arr.shape
    r = arr[:, :, 0].astype(np.int16)
    g = arr[:, :, 1].astype(np.int16)
    b = arr[:, :, 2].astype(np.int16)
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    sat = mx - mn
    lum = (r * 299 + g * 587 + b * 114) // 1000
    bg_cand = ((mn >= min_rgb) & (sat <= max_sat)) | ((lum >= bright_cut) & (sat <= 42))

    visited = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()

    def push(y: int, x: int) -> None:
        if not visited[y, x] and bg_cand[y, x]:
            visited[y, x] = True
            q.append((y, x))

    for x in range(w):
        push(0, x)
        push(h - 1, x)
    for y in range(h):
        push(y, 0)
        push(y, w - 1)

    while q:
        cy, cx = q.popleft()
        if cy > 0:
            push(cy - 1, cx)
        if cy + 1 < h:
            push(cy + 1, cx)
        if cx > 0:
            push(cy, cx - 1)
        if cx + 1 < w:
            push(cy, cx + 1)

    arr[visited, 3] = 0

    if clear_enclosed_pure_white:
        pure_white = (mn >= enclosed_thresh) & (sat <= 10) & (arr[:, :, 3] > 0)
        arr[pure_white, 3] = 0

    # 1-pass hard fringe cleanup on near-white pixels touching transparency
    alpha = arr[:, :, 3]
    transparent = alpha == 0
    touch_t = np.zeros((h, w), dtype=bool)
    touch_t[1:, :] |= transparent[:-1, :]
    touch_t[:-1, :] |= transparent[1:, :]
    touch_t[:, 1:] |= transparent[:, :-1]
    touch_t[:, :-1] |= transparent[:, 1:]
    fringe = (alpha > 0) & touch_t & (lum >= 206) & (sat <= 36)
    arr[fringe, 3] = 0

    return Image.fromarray(arr, mode="RGBA")


def crop_tight(img: Image.Image) -> Image.Image:
    bbox = img.getbbox()
    return img if bbox is None else img.crop(bbox)


def quantize_flat(img: Image.Image, n_colors: int = 20, alpha_thresh: int = 128) -> Image.Image:
    """Quantize opaque pixels to flat n_colors palette (no dither) with binary alpha."""
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    mask = arr[:, :, 3] >= alpha_thresh
    if not np.any(mask):
        arr[:, :, 3] = 0
        return Image.fromarray(arr, mode="RGBA")

    rgb = Image.fromarray(arr[:, :, :3], mode="RGB")
    q = rgb.quantize(colors=n_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    q_arr = np.array(q, dtype=np.uint8)
    out = np.zeros_like(arr)
    out[mask, :3] = q_arr[mask]
    out[mask, 3] = 255
    return Image.fromarray(out, mode="RGBA")


def quantize_keep_alpha(img: Image.Image, n_colors: int = 12, interior_alpha: int | None = None, alpha_thresh: int = 120) -> Image.Image:
    """Quantize UI frames with binary outer corners and optional translucent Terraria interior."""
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    mask = arr[:, :, 3] >= alpha_thresh
    rgb = Image.fromarray(arr[:, :, :3], mode="RGB")
    q = rgb.quantize(colors=n_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    q_arr = np.array(q, dtype=np.uint8)
    out = np.zeros_like(arr)
    out[mask, :3] = q_arr[mask]
    out[mask, 3] = 255
    if interior_alpha is not None:
        h, w = out.shape[:2]
        # Keep 3px outer border opaque; make inner flat fill translucent like Terraria!
        pad = 3 if min(h, w) <= 28 else 4
        inner_mask = np.zeros((h, w), dtype=bool)
        if h > pad * 2 and w > pad * 2:
            inner_mask[pad : h - pad, pad : w - pad] = True
            out[mask & inner_mask, 3] = interior_alpha
    return Image.fromarray(out, mode="RGBA")


def pixelize_fit(
    raw_rgba: Image.Image,
    cw: int,
    ch: int,
    n_colors: int = 20,
    align_bottom: bool = False,
    bottom_pad: int = 1,
    margin: int = 0,
    alpha_thresh: int = 120,
) -> Image.Image:
    sp = crop_tight(raw_rgba)
    max_w = max(1, cw - margin * 2)
    max_h = max(1, ch - (bottom_pad + margin if align_bottom else margin * 2))
    scale = min(max_w / max(1, sp.width), max_h / max(1, sp.height))
    nw = max(1, int(round(sp.width * scale)))
    nh = max(1, int(round(sp.height * scale)))
    small = sp.resize((nw, nh), BOX)
    small = quantize_flat(small, n_colors=n_colors, alpha_thresh=alpha_thresh)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2
    py = (ch - bottom_pad - nh) if align_bottom else (ch - nh) // 2
    canvas.alpha_composite(small, (px, py))
    return canvas


def pixelize_transform_frame(
    sprite_px: Image.Image,
    cw: int,
    ch: int,
    sx: float = 1.0,
    sy: float = 1.0,
    dx: int = 0,
    dy: int = 0,
    align_bottom: bool = True,
    bottom_pad: int = 0,
    brightness: float = 1.0,
    tint: Tuple[float, float, float] | None = None,
    outline_color: Tuple[int, int, int, int] | None = None,
) -> Image.Image:
    base = crop_tight(sprite_px)
    if brightness != 1.0 or tint is not None:
        base = tint_adjust(base, brightness=brightness, tint=tint)
    nw = max(1, int(round(base.width * sx)))
    nh = max(1, int(round(base.height * sy)))
    scaled = base.resize((nw, nh), NEAREST)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2 + dx
    py = (ch - bottom_pad - nh + dy) if align_bottom else ((ch - nh) // 2 + dy)
    canvas.alpha_composite(scaled, (px, py))
    if outline_color is not None:
        canvas = add_1px_outline(canvas, outline_color)
    return canvas


def add_1px_outline(img: Image.Image, color: Tuple[int, int, int, int]) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    op = arr[:, :, 3] > 0
    h, w = op.shape
    ring = np.zeros((h, w), dtype=bool)
    ring[1:, :] |= op[:-1, :]
    ring[:-1, :] |= op[1:, :]
    ring[:, 1:] |= op[:, :-1]
    ring[:, :-1] |= op[:, 1:]
    ring &= ~op
    out = arr.copy()
    out[ring, 0] = color[0]
    out[ring, 1] = color[1]
    out[ring, 2] = color[2]
    out[ring, 3] = color[3]
    return Image.fromarray(out, mode="RGBA")


def tint_adjust(img: Image.Image, brightness: float = 1.0, saturation: float = 1.0, tint: Tuple[float, float, float] | None = None) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    alpha = arr[:, :, 3]
    rgb = Image.fromarray(arr[:, :, :3], mode="RGB")
    if saturation != 1.0:
        rgb = ImageEnhance.Color(rgb).enhance(saturation)
    if brightness != 1.0:
        rgb = ImageEnhance.Brightness(rgb).enhance(brightness)
    rgb_arr = np.array(rgb, dtype=np.float32)
    if tint is not None:
        rgb_arr[:, :, 0] *= tint[0]
        rgb_arr[:, :, 1] *= tint[1]
        rgb_arr[:, :, 2] *= tint[2]
    out = np.zeros_like(arr)
    out[:, :, :3] = np.clip(rgb_arr, 0, 255).astype(np.uint8)
    out[:, :, 3] = alpha
    return Image.fromarray(out, mode="RGBA")


def extract_pixel_block(
    cell: Image.Image,
    out_size: int = 16,
    inset_x: float = 0.14,
    inset_top: float = 0.14,
    inset_bottom: float = 0.14,
    n_colors: int = 12,
    seamless_y: bool = False,
) -> Image.Image:
    cleaned = remove_white_bg_bfs(cell, min_rgb=218, max_sat=30, bright_cut=242)
    bbox = cleaned.getbbox()
    if bbox is None:
        return quantize_flat(cell.resize((out_size, out_size), BOX), n_colors=n_colors)
    x0, y0, x1, y1 = bbox
    bw, bh = x1 - x0, y1 - y0
    ix = int(round(bw * inset_x))
    it = int(round(bh * inset_top))
    ib = int(round(bh * inset_bottom))
    inner = cell.crop((x0 + ix, y0 + it, x1 - ix, y1 - ib)).convert("RGBA")
    tile = inner.resize((out_size, out_size), BOX)
    arr = np.array(tile, dtype=np.uint8)
    # Force opaque
    arr[:, :, 3] = 255
    tile = Image.fromarray(arr, mode="RGBA")
    tile = seamless_wrap_1d(tile, axis=1, blend_px=2)
    if seamless_y:
        tile = seamless_wrap_1d(tile, axis=0, blend_px=2)
    return quantize_flat(tile, n_colors=n_colors, alpha_thresh=1)


def seamless_wrap_1d(img: Image.Image, axis: int = 1, blend_px: int = 2) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    n = arr.shape[axis]
    bp = min(blend_px, n // 4)
    if bp <= 0:
        return img
    if axis == 1:
        left = arr[:, :bp, :].copy()
        right = arr[:, n - bp :, :].copy()
        for i in range(bp):
            w = 0.5 * (1.0 - (i + 1) / float(bp + 1))
            arr[:, i, :] = left[:, i, :] * (1.0 - w) + right[:, bp - 1 - i, :] * w
            arr[:, n - 1 - i, :] = right[:, bp - 1 - i, :] * (1.0 - w) + left[:, i, :] * w
    else:
        top = arr[:bp, :, :].copy()
        bot = arr[n - bp :, :, :].copy()
        for i in range(bp):
            w = 0.5 * (1.0 - (i + 1) / float(bp + 1))
            arr[i, :, :] = top[i, :, :] * (1.0 - w) + bot[bp - 1 - i, :, :] * w
            arr[n - 1 - i, :, :] = bot[bp - 1 - i, :, :] * (1.0 - w) + top[i, :, :] * w
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def build_grass_top(cell: Image.Image) -> Image.Image:
    """16x16 Terraria grass-top block: crisp green overhangs on top, opaque dirt body."""
    cleaned = remove_white_bg_bfs(cell, min_rgb=216, max_sat=30, bright_cut=240)
    bbox = cleaned.getbbox()
    if bbox is None:
        return extract_pixel_block(cell, 16)
    x0, y0, x1, y1 = bbox
    bw, bh = x1 - x0, y1 - y0
    ix = int(round(bw * 0.12))
    ib = int(round(bh * 0.12))
    inner = cleaned.crop((x0 + ix, y0, x1 - ix, y1 - ib))
    tile = inner.resize((16, 16), BOX)
    arr = np.array(tile, dtype=np.uint8)
    # Keep bottom 13 rows opaque solid earth
    for y in range(3, 16):
        holes = arr[y, :, 3] < 200
        if np.any(holes):
            arr[y, holes, :3] = (128, 84, 52)
            arr[y, holes, 3] = 255
    tile = Image.fromarray(arr, mode="RGBA")
    tile = quantize_flat(tile, n_colors=14, alpha_thresh=120)
    return seamless_wrap_1d(tile, axis=1, blend_px=1)


def build_platform_tile(cell: Image.Image, out_w: int = 16, out_h: int = 8) -> Image.Image:
    cleaned = remove_white_bg_bfs(cell, min_rgb=216, max_sat=30, bright_cut=240)
    sp = crop_tight(cleaned)
    tx = max(1, int(round(sp.width * 0.10)))
    if sp.width - tx * 2 > 16:
        sp = sp.crop((tx, 0, sp.width - tx, sp.height))
    small = sp.resize((out_w, out_h), BOX)
    return quantize_flat(small, n_colors=10, alpha_thresh=120)


def make_pixel_bg(src_path: Path, out_w: int = 320, out_h: int = 180, n_colors: int = 32) -> Image.Image:
    raw = Image.open(src_path).convert("RGBA")
    scale = max(out_w / raw.width, out_h / raw.height)
    nw = int(round(raw.width * scale))
    nh = int(round(raw.height * scale))
    img = raw.resize((nw, nh), BOX)
    cx = (nw - out_w) // 2
    cy = (nh - out_h) // 2
    img = img.crop((cx, cy, cx + out_w, cy + out_h))
    # Gentle edge wrap blend before flat quantization so zero seam AND zero blur
    arr = np.array(img, dtype=np.float32)
    sw = 20
    out = arr.copy()
    for i in range(sw):
        t = i / float(max(sw - 1, 1))
        a = 0.5 * (1.0 + math.cos(math.pi * t))
        out[:, i, :] = arr[:, i, :] * (1.0 - a * 0.5) + arr[:, out_w - 1 - i, :] * (a * 0.5)
        out[:, out_w - 1 - i, :] = arr[:, out_w - 1 - i, :] * (1.0 - a * 0.5) + arr[:, i, :] * (a * 0.5)
    out[:, :, 3] = 255
    return quantize_flat(Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), mode="RGBA"), n_colors=n_colors, alpha_thresh=1)


def make_pixel_atmo_layer(out_w: int = 320, out_h: int = 180, kind: str = "forest", seed: int = 1) -> Image.Image:
    """Crisp binary-alpha 1px-2px floating pixel motes & tiny pixel clouds (NO Gaussian blur)."""
    rng = np.random.default_rng(seed)
    canvas = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    if kind == "forest":
        # Tiny drifting pixel birds / golden pollen motes
        for _ in range(18):
            x = int(rng.integers(4, out_w - 4))
            y = int(rng.integers(40, out_h - 32))
            draw.point((x, y), fill=(255, 242, 168, 220))
    elif kind == "cavern":
        for i in range(24):
            x = int(rng.integers(4, out_w - 4))
            y = int(rng.integers(14, out_h - 14))
            c = (92, 232, 255, 220) if i % 2 == 0 else (188, 128, 255, 200)
            draw.point((x, y), fill=c)
    else:
        for i in range(28):
            x = int(rng.integers(4, out_w - 4))
            y = int(rng.integers(12, out_h - 12))
            c = (255, 198, 68, 235) if i % 2 == 0 else (255, 112, 42, 220)
            draw.rectangle((x, y, x + 1, y + 1), fill=c) if i % 5 == 0 else draw.point((x, y), fill=c)
    return canvas


def draw_pixel_grass_tuft(variant: int) -> Image.Image:
    """16x12 flat crisp Terraria pixel grass & tiny 2px flower."""
    img = Image.new("RGBA", (16, 12), (0, 0, 0, 0))
    px = img.load()
    dk = (32, 88, 36, 255)
    md = (68, 168, 56, 255)
    hi = (142, 224, 72, 255)
    blades = [(2, 11, 5), (5, 11, 3), (8, 11, 4), (11, 11, 6), (13, 11, 8)] if variant == 0 else [(2, 11, 6), (5, 11, 4), (8, 11, 3), (11, 11, 5), (14, 11, 7)]
    for x, y0, yt in blades:
        for y in range(yt, y0 + 1):
            px[x, y] = hi if y == yt else (md if y < y0 - 1 else dk)
            if x > 0 and y >= y0 - 2:
                px[x - 1, y] = dk
    if variant == 1:
        # 2x2 crisp yellow flower
        for dx, dy in [(0, 0), (1, 0), (0, 1), (1, 1)]:
            px[7 + dx, 2 + dy] = (255, 228, 84, 255)
        px[8, 3] = (255, 148, 42, 255)
    return img


def draw_pixel_spikes() -> Image.Image:
    """16x12 crisp flat Terraria iron spikes."""
    img = Image.new("RGBA", (16, 12), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    out = (20, 18, 28, 255)
    for ox in (0, 8):
        d.polygon([(ox, 11), (ox + 4, 1), (ox + 7, 11)], fill=(128, 138, 164, 255), outline=out)
        d.line((ox + 4, 2, ox + 2, 10), fill=(214, 224, 242, 255))
        d.line((ox + 4, 3, ox + 6, 10), fill=(72, 78, 98, 255))
    d.rectangle((0, 10, 15, 11), fill=(52, 54, 72, 255))
    return img


def pack_strip(frames: list[Image.Image]) -> Image.Image:
    fw, fh = frames[0].size
    strip = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        strip.alpha_composite(fr, (i * fw, 0))
    return strip


def add_top_pixel_rim(tile: Image.Image, color: Tuple[int, int, int, int], rows: int = 2) -> Image.Image:
    arr = np.array(tile.convert("RGBA"), dtype=np.uint8)
    for y in range(min(rows, arr.shape[0])):
        for x in range(arr.shape[1]):
            if y == 0 or (x + y) % 2 == 0:
                arr[y, x] = color
    return Image.fromarray(arr, mode="RGBA")


def build_lava_strip(molten_tile: Image.Image) -> Image.Image:
    f0 = add_top_pixel_rim(tint_adjust(molten_tile, brightness=1.18), (255, 178, 42, 255), 2)
    rolled = Image.fromarray(np.roll(np.array(molten_tile), 5, axis=1), mode="RGBA")
    f1 = add_top_pixel_rim(tint_adjust(rolled, brightness=1.28), (255, 228, 84, 255), 2)
    return pack_strip([f0, f1])


def make_dim_pixel_socket(icon: Image.Image) -> Image.Image:
    arr = np.array(icon.convert("RGBA"), dtype=np.float32)
    m = arr[:, :, 3] > 0
    lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    arr[m, 0] = np.clip(lum[m] * 0.25 + 22.0, 0, 255)
    arr[m, 1] = np.clip(lum[m] * 0.24 + 24.0, 0, 255)
    arr[m, 2] = np.clip(lum[m] * 0.30 + 36.0, 0, 255)
    arr[m, 3] = 255
    return Image.fromarray(arr.astype(np.uint8), mode="RGBA")


def make_half_heart(full: Image.Image, empty: Image.Image) -> Image.Image:
    out = empty.copy()
    w, h = full.size
    out.paste(full.crop((0, 0, w // 2, h)), (0, 0))
    return out


def make_hero_marker(hero_idle_px: Image.Image) -> Image.Image:
    """Tightly crop onto the new hooded Emberwell Delver's mask & glowing amber eyes (skip left scarf)."""
    sp = crop_tight(hero_idle_px)
    x0 = int(round(sp.width * 0.36))
    x1 = int(round(sp.width * 0.94))
    y0 = 0
    y1 = int(round(sp.height * 0.44))
    head = sp.crop((x0, y0, max(x0 + 8, x1), max(12, y1)))
    return pixelize_fit(head, 16, 16, n_colors=16, align_bottom=False, margin=1)


def add_slime_ember_core(slime_px: Image.Image) -> Image.Image:
    """Add a crisp 4px warm golden-orange pixel ember core glowing inside the slime's jelly belly."""
    out = slime_px.copy()
    bbox = out.getbbox()
    if bbox is None:
        return out
    x0, y0, x1, y1 = bbox
    cx = (x0 + x1) // 2 + 2
    cy = int(y0 + (y1 - y0) * 0.72)
    px = out.load()
    pts = [
        # Subtle warm ember glow rim
        (cx - 1, cy - 1, (224, 96, 24, 255)),
        (cx + 1, cy - 1, (224, 96, 24, 255)),
        (cx - 1, cy + 1, (196, 68, 22, 255)),
        (cx + 1, cy + 1, (196, 68, 22, 255)),
        # Crisp 4px+ golden-orange ember core diamond
        (cx, cy - 1, (255, 168, 42, 255)),
        (cx - 1, cy, (244, 126, 27, 255)),
        (cx, cy, (255, 244, 168, 255)),
        (cx + 1, cy, (244, 126, 27, 255)),
        (cx, cy + 1, (244, 118, 24, 255)),
    ]
    for x, y, col in pts:
        if 0 <= x < out.width and 0 <= y < out.height and px[x, y][3] > 0:
            px[x, y] = col
    return out


def build_sky_night(src_path: Path, out_w: int = 320, out_h: int = 180) -> Image.Image:
    """Derive exact pixel-locked 28-color midnight sky from sky_twilight.png / SRC_BG_FOREST."""
    day = make_pixel_bg(src_path, out_w, out_h, 32)
    arr = np.array(day, dtype=np.int16)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    sat = mx - mn
    lum = (r * 299 + g * 587 + b * 114) // 1000
    yy, _ = np.mgrid[0:out_h, 0:out_w]

    out = np.zeros_like(arr, dtype=np.uint8)
    out[:, :, 3] = 255

    # Exact color-region remap matching sky_twilight.png's 32 quantized palette clusters!
    # Start with midnight sky base gradient by y band
    for y_idx in range(out_h):
        if y_idx < 22:
            out[y_idx, :, :3] = (13, 18, 40)    # #0d1228
        elif y_idx < 46:
            out[y_idx, :, :3] = (21, 28, 61)    # #151c3d
        elif y_idx < 68:
            out[y_idx, :, :3] = (31, 36, 79)    # #1f244f
        else:
            out[y_idx, :, :3] = (44, 39, 84)    # #2c2754

    # Track pure-sky mask for clean star placement
    is_sky = np.zeros((out_h, out_w), dtype=bool)
    # 1) Blue sky bands
    m_sky1 = (r < 92) & (b >= 220) & (g >= 158)
    m_sky2 = (r >= 92) & (r < 118) & (b >= 220)
    m_sky3 = (r >= 118) & (r < 146) & (b >= 228)
    m_sky4 = (r >= 146) & (r < 185) & (b >= 218)
    out[m_sky1, :3] = (13, 18, 40)   # #0d1228
    out[m_sky2, :3] = (21, 28, 61)   # #151c3d
    out[m_sky3, :3] = (27, 35, 74)   # #1b234a
    out[m_sky4, :3] = (31, 36, 79)   # #1f244f
    is_sky |= m_sky1 | m_sky2 | m_sky3 | m_sky4

    # 2) Upper horizon grey-silver & warm peach bands (strictly y < 112 so rocks/flowers stay land!)
    m_haze = (r >= 186) & (r < 210) & (g >= 196) & (b >= 195) & (b < 216) & (yy < 110)
    m_peach = (r >= 210) & (g >= 192) & (b >= 150) & (r >= b + 12) & (yy < 112)
    out[m_haze, :3] = (38, 37, 82)   # #262552
    out[m_peach, :3] = (44, 39, 84)  # #2c2754
    is_sky |= m_haze | m_peach

    # 3) Moonlit clouds (keep crisp 2-tone slate-blue shapes!)
    m_cloud_hi = (r >= 226) & (g >= 230) & (b >= 226) & (yy < 90)
    m_cloud_sh = (r >= 196) & (r < 228) & (b >= 224) & (g >= 214) & (yy < 90)
    out[m_cloud_sh, :3] = (56, 72, 112)   # #384870
    out[m_cloud_hi, :3] = (82, 100, 148)  # #526494

    # 4) Distant misty ridges & mountains (layered moonlit teal/indigo!)
    m_far_hi = (r >= 126) & (r < 152) & (g >= 182) & (b >= 168) & (b < 196)
    m_far_mid = (r >= 108) & (r < 130) & (g >= 164) & (b >= 156) & (b < 186)
    m_mid_ridge = (r >= 76) & (r < 106) & (g >= 134) & (g < 162) & (b >= 128) & (b < 152)
    out[m_far_hi, :3] = (46, 80, 102)
    out[m_far_mid, :3] = (36, 64, 84)
    out[m_mid_ridge, :3] = (28, 52, 68)

    # 5) Pines, rolling midground hills & foreground lush grass
    m_fg_hi = (g >= 182) & (r >= 68) & (b <= 145)
    m_fg_mid = (g >= 145) & (g < 196) & (r < 72) & (b <= 140)
    m_pine_mid = (g >= 115) & (g < 146) & (b <= 120)
    m_pine_dk = (g < 116) & (r < 75) & (b <= 105)
    out[m_fg_hi, :3] = (38, 86, 82)
    out[m_fg_mid, :3] = (30, 68, 68)      # #1e4444
    out[m_pine_mid, :3] = (22, 50, 56)    # #163238
    out[m_pine_dk, :3] = (14, 32, 40)     # #0e2028

    # 6) Ground rocks (low-sat grey-brown in lower region) & meadow flowers
    m_rock = (sat <= 32) & (yy >= 120) & (lum >= 120) & (lum < 218)
    m_flower = (r >= 210) & (g >= 195) & (yy >= 120)
    out[m_rock, :3] = (44, 56, 72)
    out[m_flower, :3] = (218, 178, 92)

    img = Image.fromarray(out, mode="RGBA")
    draw = ImageDraw.Draw(img)

    # Crisp 1px-2px twinkling white/cyan pixel stars strictly in open sky (not clouds/hills)
    rng = np.random.default_rng(771)
    for i in range(60):
        sx = int(rng.integers(4, out_w - 4))
        sy = int(rng.integers(3, 76))
        if not is_sky[sy, sx] or m_cloud_hi[sy, sx] or m_cloud_sh[sy, sx]:
            continue
        col = (242, 246, 255, 255) if i % 3 else (142, 224, 255, 255)
        draw.point((sx, sy), fill=col)
        if i % 9 == 0:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= sx + dx < out_w and 0 <= sy + dy < out_h and is_sky[sy + dy, sx + dx]:
                    draw.point((sx + dx, sy + dy), fill=(116, 168, 224, 255))

    # Chunky crisp pale-gold 16-bit pixel crescent moon in upper-right sky
    mx_c, my_c = 258, 28
    for dy in range(-12, 13):
        for dx in range(-12, 13):
            x, y = mx_c + dx, my_c + dy
            if not (0 <= x < out_w and 0 <= y < out_h):
                continue
            d_main = math.hypot(dx, dy)
            d_cut = math.hypot(dx - 4.5, dy + 2.2)
            if d_main <= 9.8 and d_cut >= 7.6:
                if d_main > 8.6 or d_cut < 8.4:
                    col = (255, 248, 209, 255)
                else:
                    col = (244, 214, 118, 255)
                img.putpixel((x, y), col)

    # Scattered warm 2px golden fireflies over lower trees & meadow
    for i in range(24):
        fx = int(rng.integers(8, out_w - 8))
        fy = int(rng.integers(108, out_h - 10))
        if i % 3 == 0:
            draw.rectangle((fx, fy, fx + 1, fy + 1), fill=(255, 218, 88, 255))
        else:
            draw.point((fx, fy), fill=(255, 192, 64, 255))
            if fx + 1 < out_w:
                draw.point((fx + 1, fy), fill=(184, 122, 36, 255))

    return quantize_flat(img, n_colors=28, alpha_thresh=1)


def build_far_night_stars(out_w: int = 320, out_h: int = 180) -> Image.Image:
    """Crisp binary-alpha twinkling white/cyan pixel stars (upper) + warm golden fireflies (lower)."""
    rng = np.random.default_rng(909)
    canvas = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    # Upper half: crisp 1px-2px twinkling white/cyan stars
    for i in range(64):
        x = int(rng.integers(2, out_w - 3))
        y = int(rng.integers(2, out_h // 2 - 4))
        col = (248, 250, 255, 255) if i % 3 != 0 else (138, 232, 255, 255)
        if i % 7 == 0:
            draw.rectangle((x, y, x + 1, y + 1), fill=col)
        else:
            draw.point((x, y), fill=col)
        if i % 13 == 0:
            draw.point((x - 1, y), fill=(120, 184, 236, 255))
            draw.point((x + 1, y), fill=(120, 184, 236, 255))
            draw.point((x, y - 1), fill=(120, 184, 236, 255))
            draw.point((x, y + 1), fill=(120, 184, 236, 255))
    # Lower half: tiny warm golden 1px-2px pixel fireflies
    for i in range(28):
        x = int(rng.integers(4, out_w - 5))
        y = int(rng.integers(out_h // 2 + 8, out_h - 6))
        col = (255, 232, 118, 255) if i % 2 == 0 else (255, 178, 56, 255)
        if i % 3 == 0:
            draw.rectangle((x, y, x + 1, y + 1), fill=col)
        else:
            draw.point((x, y), fill=col)
    return canvas


def build_pixel_light_mask(size: int = 64) -> Image.Image:
    """Crisp stepped 4-ring concentric pixel light circle (pure white RGB, zero blur)."""
    arr = np.zeros((size, size, 4), dtype=np.uint8)
    arr[:, :, 0] = 255
    arr[:, :, 1] = 255
    arr[:, :, 2] = 255
    cx = (size - 1) / 2.0
    cy = (size - 1) / 2.0
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - cx, y - cy)
            if d <= 10.0:
                a = 255
            elif d <= 18.0:
                a = 170
            elif d <= 25.0:
                a = 95
            elif d <= 31.0:
                a = 35
            else:
                a = 0
            arr[y, x, 3] = a
    return Image.fromarray(arr, mode="RGBA")


def build_emberwell_v2_assets() -> None:
    """Update ONLY hero_sheet, t_hero_marker, 7 enemy/boss sheets, and 3 Night Mode assets."""
    ensure_dirs()

    print("[1/4] Building NEW Emberwell Delver hero_sheet (320x48, 8x 40x48) & t_hero_marker (16x16)...")
    hero_sheet_src = Image.open(SRC_EMBER_HERO).convert("RGBA")
    # 2x2 grid: Idle, Run A, Run B, Jump/Leap
    h_idle = pixelize_fit(remove_white_bg_bfs(split_grid_cell(hero_sheet_src, 2, 2, 0, 0)), 40, 48, n_colors=22, align_bottom=True, bottom_pad=0)
    h_run_a = pixelize_fit(remove_white_bg_bfs(split_grid_cell(hero_sheet_src, 2, 2, 1, 0)), 40, 48, n_colors=22, align_bottom=True, bottom_pad=0)
    h_run_b = pixelize_fit(remove_white_bg_bfs(split_grid_cell(hero_sheet_src, 2, 2, 0, 1)), 40, 48, n_colors=22, align_bottom=True, bottom_pad=0)
    h_jump = pixelize_fit(remove_white_bg_bfs(split_grid_cell(hero_sheet_src, 2, 2, 1, 1)), 40, 48, n_colors=22, align_bottom=True, bottom_pad=0)

    hero_frames = [
        pixelize_transform_frame(h_idle, 40, 48, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_idle, 40, 48, dy=1, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_run_a, 40, 48, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_run_a, 40, 48, dy=-1, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_run_b, 40, 48, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_run_b, 40, 48, dy=-1, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_jump, 40, 48, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(h_idle, 40, 48, brightness=1.08, align_bottom=True, bottom_pad=0, outline_color=(72, 232, 255, 255)),
    ]
    pack_strip(hero_frames).save(ACTORS_DIR / "hero_sheet.png")
    make_hero_marker(h_idle).save(UI_DIR / "t_hero_marker.png")

    print("[2/4] Upgrading 7 high-craft Emberwell enemy & boss sprite sheets...")
    sa = Image.open(SRC_SIDE_ACTORS).convert("RGBA")
    sb = Image.open(SRC_SIDE_BOSSES).convert("RGBA")

    # side_actors_hero_enemies (3x2 grid)
    slime_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sa, 3, 2, 2, 0)), 34, 28, n_colors=18, align_bottom=True, bottom_pad=0)
    slime_px = add_slime_ember_core(slime_px)
    bat_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sa, 3, 2, 0, 1)), 36, 28, n_colors=18, align_bottom=False, margin=0)
    skel_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sa, 3, 2, 1, 1), clear_enclosed_pure_white=True, enclosed_thresh=246), 40, 48, n_colors=20, align_bottom=True, bottom_pad=0)
    cult_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sa, 3, 2, 2, 1)), 40, 48, n_colors=22, align_bottom=True, bottom_pad=0)

    # side_bosses_weapons (3x3 grid)
    brute_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sb, 3, 3, 0, 0), clear_enclosed_pure_white=True, enclosed_thresh=246), 48, 52, n_colors=22, align_bottom=True, bottom_pad=0)
    bslime_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sb, 3, 3, 1, 0)), 64, 58, n_colors=22, align_bottom=True, bottom_pad=0)
    bdemon_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(sb, 3, 3, 2, 0), clear_enclosed_pure_white=True, enclosed_thresh=246), 72, 72, n_colors=22, align_bottom=True, bottom_pad=0)

    pack_strip([
        pixelize_transform_frame(slime_px, 34, 28, dy=0),
        pixelize_transform_frame(slime_px, 34, 28, sx=1.08, sy=0.88),
        pixelize_transform_frame(slime_px, 34, 28, sx=0.92, sy=1.08, dy=-1),
    ]).save(ACTORS_DIR / "slime_sheet.png")

    pack_strip([
        pixelize_transform_frame(bat_px, 36, 28, align_bottom=False, dy=-2),
        pixelize_transform_frame(bat_px, 36, 28, sy=0.84, align_bottom=False, dy=1),
        pixelize_transform_frame(bat_px, 36, 28, align_bottom=False, dy=2),
    ]).save(ACTORS_DIR / "bat_sheet.png")

    pack_strip([
        pixelize_transform_frame(skel_px, 40, 48, dy=0),
        pixelize_transform_frame(skel_px, 40, 48, sy=0.97, dy=0),
        pixelize_transform_frame(skel_px, 40, 48, dy=-1),
        pixelize_transform_frame(skel_px, 40, 48, sx=1.03, sy=0.97, dy=0),
    ]).save(ACTORS_DIR / "skeleton_sheet.png")

    pack_strip([
        pixelize_transform_frame(cult_px, 40, 48, align_bottom=False, dy=0),
        pixelize_transform_frame(cult_px, 40, 48, align_bottom=False, dy=-2, brightness=1.08),
        pixelize_transform_frame(cult_px, 40, 48, align_bottom=False, dy=1),
    ]).save(ACTORS_DIR / "cultist_sheet.png")

    pack_strip([
        pixelize_transform_frame(brute_px, 48, 52, dy=0),
        pixelize_transform_frame(brute_px, 48, 52, sx=1.04, sy=0.95),
        pixelize_transform_frame(brute_px, 48, 52, dy=-1),
    ]).save(ACTORS_DIR / "brute_sheet.png")

    pack_strip([
        pixelize_transform_frame(bslime_px, 64, 58, dy=0),
        pixelize_transform_frame(bslime_px, 64, 58, sx=1.06, sy=0.90),
        pixelize_transform_frame(bslime_px, 64, 58, sx=0.94, sy=1.06, dy=-2),
    ]).save(ACTORS_DIR / "boss_slime_sheet.png")

    pack_strip([
        pixelize_transform_frame(bdemon_px, 72, 72, dy=0, align_bottom=True),
        pixelize_transform_frame(bdemon_px, 72, 72, dy=-2, brightness=1.09, align_bottom=True),
        pixelize_transform_frame(bdemon_px, 72, 72, dy=1, align_bottom=True),
        pixelize_transform_frame(bdemon_px, 72, 72, dy=-1, brightness=1.06, align_bottom=True),
    ]).save(ACTORS_DIR / "boss_demon_sheet.png")

    print("[3/4] Generating Night Mode assets (sky_night, far_night_stars, pixel_light_mask)...")
    build_sky_night(SRC_BG_FOREST, 320, 180).save(BG_DIR / "sky_night.png")
    build_far_night_stars(320, 180).save(BG_DIR / "far_night_stars.png")
    build_pixel_light_mask(64).save(UI_DIR / "pixel_light_mask.png")

    print("[4/4] Rendering 3x NEAREST Emberwell v2 QA contact sheet & Night Mode composite...")
    build_emberwell_v2_overview()


def build_emberwell_v2_overview() -> None:
    """3x NEAREST QA overview showing hero (all 8 frames), 7 enemies/bosses, t_hero_marker, night assets, and Day/Night scene compare."""
    scale = 2  # keep huge sprite strips crisp and super readable at 1440px wide
    chk_a = (36, 32, 54, 255)
    chk_b = (48, 42, 72, 255)
    bg_dark = (16, 14, 26, 255)
    pad = 24
    cw = 1360

    def draw_checker(canvas: Image.Image, x: int, y: int, w: int, h: int, cell: int = 12) -> None:
        d = ImageDraw.Draw(canvas)
        for cy in range(0, h, cell):
            for cx in range(0, w, cell):
                col = chk_a if ((cx // cell + cy // cell) & 1) == 0 else chk_b
                d.rectangle([x + cx, y + cy, x + min(w, cx + cell) - 1, y + min(h, cy + cell) - 1], fill=col)

    items = [
        ("hero_sheet (320x48, 8f @ 3x)", ACTORS_DIR / "hero_sheet.png", 3),
        ("slime_sheet (102x28, 3f @ 3x)", ACTORS_DIR / "slime_sheet.png", 3),
        ("bat_sheet (108x28, 3f @ 3x)", ACTORS_DIR / "bat_sheet.png", 3),
        ("skeleton_sheet (160x48, 4f @ 2x)", ACTORS_DIR / "skeleton_sheet.png", 2),
        ("cultist_sheet (120x48, 3f @ 2x)", ACTORS_DIR / "cultist_sheet.png", 2),
        ("brute_sheet (144x52, 3f @ 2x)", ACTORS_DIR / "brute_sheet.png", 2),
        ("boss_slime_sheet (192x58, 3f @ 2x)", ACTORS_DIR / "boss_slime_sheet.png", 2),
        ("boss_demon_sheet (288x72, 4f @ 2x)", ACTORS_DIR / "boss_demon_sheet.png", 2),
        ("t_hero_marker (16x16 @ 4x)", UI_DIR / "t_hero_marker.png", 4),
        ("pixel_light_mask (64x64 @ 3x)", UI_DIR / "pixel_light_mask.png", 3),
    ]

    # Layout rows
    placements = []
    yc = pad + 32
    xc = pad
    rh = 0
    for label, path, sc in items:
        im = Image.open(path).convert("RGBA")
        sw, sh = im.width * sc, im.height * sc
        box_w = max(sw, 180)
        if xc + box_w > cw - pad:
            xc = pad
            yc += rh + 34
            rh = 0
        placements.append((label, im, sw, sh, xc, yc))
        xc += box_w + 18
        rh = max(rh, sh)
    yc += rh + 46

    # Sky Day vs Night side-by-side (320x180 @ 2x = 640x360 each)
    night_row_y = yc
    yc += 360 + 44
    # far_night_stars on dark checker + pixel-locked Night scene composite preview
    comp_row_y = yc
    yc += 360 + pad + 12

    sheet = Image.new("RGBA", (cw, yc), bg_dark)
    d = ImageDraw.Draw(sheet)
    d.text((pad, 14), "EMBERWELL v2 - HERO, ENEMIES/BOSSES & NIGHT MODE QA SHEET (NEAREST)", fill=(255, 232, 138, 255))

    for label, im, sw, sh, x, y in placements:
        draw_checker(sheet, x, y, sw, sh, 12)
        sheet.alpha_composite(im.resize((sw, sh), NEAREST), (x, y))
        d.rectangle([x - 1, y - 1, x + sw, y + sh], outline=(86, 94, 136, 255))
        d.text((x, y + sh + 6), label, fill=(216, 222, 240, 255))

    # Row: sky_twilight vs sky_night (2x NEAREST)
    d.line([(pad, night_row_y - 12), (cw - pad, night_row_y - 12)], fill=(78, 86, 124, 255))
    d.text((pad, night_row_y - 26), "PIXEL-LOCKED DAY vs NIGHT SKY COMPARISON (320x180 @ 2x)", fill=(168, 247, 255, 255))
    day_sky = Image.open(BG_DIR / "sky_twilight.png").convert("RGBA").resize((640, 360), NEAREST)
    night_sky = Image.open(BG_DIR / "sky_night.png").convert("RGBA").resize((640, 360), NEAREST)
    sheet.alpha_composite(day_sky, (pad, night_row_y))
    d.rectangle([pad - 1, night_row_y - 1, pad + 640, night_row_y + 360], outline=(244, 180, 27, 255))
    d.text((pad, night_row_y + 364), "sky_twilight.png (Day)", fill=(255, 232, 138, 255))

    nx = pad + 640 + 24
    sheet.alpha_composite(night_sky, (nx, night_row_y))
    d.rectangle([nx - 1, night_row_y - 1, nx + 640, night_row_y + 360], outline=(72, 232, 255, 255))
    d.text((nx, night_row_y + 364), "sky_night.png (Night, 28 flat colors)", fill=(168, 247, 255, 255))

    # Row: far_night_stars alone + Night Mode scene composite with Hero & stepped pixel lights
    stars_im = Image.open(BG_DIR / "far_night_stars.png").convert("RGBA").resize((640, 360), NEAREST)
    draw_checker(sheet, pad, comp_row_y, 640, 360, 16)
    sheet.alpha_composite(stars_im, (pad, comp_row_y))
    d.rectangle([pad - 1, comp_row_y - 1, pad + 640, comp_row_y + 360], outline=(92, 133, 214, 255))
    d.text((pad, comp_row_y + 364), "far_night_stars.png (binary alpha stars + fireflies)", fill=(216, 222, 240, 255))

    # Night Mode composite mockup
    scene = night_sky.copy()
    scene.alpha_composite(stars_im)
    # Apply subtle additive stepped light halos on hero/torch/slime
    lm = Image.open(UI_DIR / "pixel_light_mask.png").convert("RGBA")
    def add_glow(dst: Image.Image, gx: int, gy: int, size: int, rgb: tuple[int, int, int]) -> None:
        m = np.array(lm.resize((size, size), NEAREST), dtype=np.float32)
        a = m[:, :, 3:4] / 255.0 * 0.55
        glow_arr = np.zeros((size, size, 4), dtype=np.uint8)
        glow_arr[:, :, 0] = rgb[0]
        glow_arr[:, :, 1] = rgb[1]
        glow_arr[:, :, 2] = rgb[2]
        glow_arr[:, :, 3] = np.clip(a[:, :, 0] * 255, 0, 255).astype(np.uint8)
        dst.alpha_composite(Image.fromarray(glow_arr, mode="RGBA"), (gx - size // 2, gy - size // 2))

    ground_y = 296
    grass = Image.open(TILES_DIR / "grass_top.png").convert("RGBA").resize((32, 32), NEAREST)
    dirt = Image.open(TILES_DIR / "dirt.png").convert("RGBA").resize((32, 32), NEAREST)
    for tx in range(0, 640, 32):
        scene.alpha_composite(tint_adjust(grass, brightness=0.62, tint=(0.82, 0.88, 1.15)), (tx, ground_y))
        scene.alpha_composite(tint_adjust(dirt, brightness=0.56, tint=(0.82, 0.88, 1.15)), (tx, ground_y + 32))
    add_glow(scene, 190, ground_y - 42, 160, (255, 176, 82))
    add_glow(scene, 370, ground_y - 24, 110, (255, 164, 56))
    add_glow(scene, 510, ground_y - 60, 140, (255, 128, 48))

    hs = Image.open(ACTORS_DIR / "hero_sheet.png").convert("RGBA")
    h0 = hs.crop((0, 0, 40, 48)).resize((80, 96), NEAREST)
    scene.alpha_composite(h0, (150, ground_y - 96))
    ss = Image.open(ACTORS_DIR / "slime_sheet.png").convert("RGBA")
    s0 = ss.crop((0, 0, 34, 28)).resize((68, 56), NEAREST)
    scene.alpha_composite(s0, (336, ground_y - 56))
    ds = Image.open(ACTORS_DIR / "boss_demon_sheet.png").convert("RGBA")
    d0 = ds.crop((0, 0, 72, 72)).resize((144, 144), NEAREST)
    scene.alpha_composite(d0, (440, ground_y - 144))

    sheet.alpha_composite(scene, (nx, comp_row_y))
    d.rectangle([nx - 1, comp_row_y - 1, nx + 640, comp_row_y + 360], outline=(255, 176, 82, 255))
    d.text((nx, comp_row_y + 364), "Night Mode composite preview (hero + ember slime + demon lord + stepped lights)", fill=(255, 218, 118, 255))

    OVERVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(OVERVIEW_OUT, format="PNG")
    print("DONE! QA Overview:", OVERVIEW_OUT)


def build_contact_sheet() -> None:
    items: list[Tuple[str, Image.Image]] = []
    for folder in (TILES_DIR, ACTORS_DIR, WEAPONS_DIR, UI_DIR):
        for p in sorted(folder.glob("*.png")):
            img = Image.open(p).convert("RGBA")
            if "sheet" in p.name:
                if p.name == "lava_sheet.png":
                    img = img.crop((0, 0, img.width // 2, img.height))
                elif p.name in ("torch_wall_sheet.png", "campfire_sheet.png", "slime_sheet.png", "bat_sheet.png", "cultist_sheet.png", "brute_sheet.png", "boss_slime_sheet.png"):
                    img = img.crop((0, 0, img.width // 3, img.height))
                elif p.name in ("portal_open_sheet.png", "skeleton_sheet.png", "boss_demon_sheet.png"):
                    img = img.crop((0, 0, img.width // 4, img.height))
                elif p.name == "hero_sheet.png":
                    img = img.crop((0, 0, img.width // 8, img.height))
            items.append((p.stem, img))

    cols = 8
    cell_w, cell_h = 128, 128
    rows = max(1, (len(items) + cols - 1) // cols)
    sheet = Image.new("RGBA", (cols * cell_w, rows * cell_h), (28, 30, 48, 255))
    draw = ImageDraw.Draw(sheet)
    for idx, (name, im) in enumerate(items):
        r, c = divmod(idx, cols)
        ox, oy = c * cell_w, r * cell_h
        draw.rectangle((ox + 2, oy + 2, ox + cell_w - 3, oy + cell_h - 3), outline=(56, 62, 92, 255))
        # Integer NEAREST upscale inside cell so every crisp pixel shines!
        max_s = max(1, min((cell_w - 20) // max(1, im.width), (cell_h - 34) // max(1, im.height)))
        if max_s >= 1:
            thumb = im.resize((im.width * max_s, im.height * max_s), NEAREST)
        else:
            sc = min((cell_w - 20) / im.width, (cell_h - 34) / im.height)
            thumb = im.resize((max(1, int(im.width * sc)), max(1, int(im.height * sc))), NEAREST)
        sheet.alpha_composite(thumb, (ox + (cell_w - thumb.width) // 2, oy + (cell_h - 22 - thumb.height) // 2))
        draw.text((ox + 6, oy + cell_h - 18), name[:17], fill=(242, 238, 210, 255))

    sheet.save(SCRATCH_DIR / "terraria_pixel_contact_sheet.png")


def draw_9patch_pil(tex: Image.Image, target_w: int, target_h: int, m: int) -> Image.Image:
    """Clean pixel-art 9-patch renderer for the mockup preview."""
    sw, sh = tex.size
    out = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    # Corners
    out.paste(tex.crop((0, 0, m, m)), (0, 0))
    out.paste(tex.crop((sw - m, 0, sw, m)), (target_w - m, 0))
    out.paste(tex.crop((0, sh - m, m, sh)), (0, target_h - m))
    out.paste(tex.crop((sw - m, sh - m, sw, sh)), (target_w - m, target_h - m))
    # Edges
    if target_w > m * 2:
        out.paste(tex.crop((m, 0, sw - m, m)).resize((target_w - m * 2, m), NEAREST), (m, 0))
        out.paste(tex.crop((m, sh - m, sw - m, sh)).resize((target_w - m * 2, m), NEAREST), (m, target_h - m))
    if target_h > m * 2:
        out.paste(tex.crop((0, m, m, sh - m)).resize((m, target_h - m * 2), NEAREST), (0, m))
        out.paste(tex.crop((sw - m, m, sw, sh - m)).resize((m, target_h - m * 2), NEAREST), (target_w - m, m))
    if target_w > m * 2 and target_h > m * 2:
        out.paste(tex.crop((m, m, sw - m, sh - m)).resize((target_w - m * 2, target_h - m * 2), NEAREST), (m, m))
    return out


def build_scene_preview() -> None:
    """1280x720 true 3x-pixel scene + authentic Terraria pixel HUD preview."""
    w, h = 1280, 720
    canvas = Image.open(BG_DIR / "sky_twilight.png").convert("RGBA").resize((w, h), NEAREST)
    canvas.alpha_composite(Image.open(BG_DIR / "far_mountains.png").convert("RGBA").resize((w, h), NEAREST))

    tile_px = 48  # exact 3x of 16x16!
    ground_y = 528
    grass = Image.open(TILES_DIR / "grass_top.png").convert("RGBA").resize((tile_px, tile_px), NEAREST)
    dirt = Image.open(TILES_DIR / "dirt.png").convert("RGBA").resize((tile_px, tile_px), NEAREST)
    for tx in range(0, w + tile_px, tile_px):
        canvas.alpha_composite(grass, (tx, ground_y))
        for ty in range(ground_y + tile_px, h, tile_px):
            d_tile = dirt
            depth = (ty - ground_y) // tile_px
            if depth >= 2:
                d_tile = tint_adjust(dirt, brightness=max(0.68, 1.0 - (depth - 1) * 0.14))
            canvas.alpha_composite(d_tile, (tx, ty))

    # Wooden bridge platform (3x)
    plat = Image.open(TILES_DIR / "platform_wood.png").convert("RGBA").resize((tile_px, 24), NEAREST)
    for px in range(720, 720 + tile_px * 5, tile_px):
        canvas.alpha_composite(plat, (px, 348))

    # Grounded pixel tree (3x)
    tree = Image.open(TILES_DIR / "tree_prop.png").convert("RGBA")
    tree3 = tree.resize((tree.width * 3, tree.height * 3), NEAREST)
    canvas.alpha_composite(tree3, (90, ground_y - tree3.height + 6))
    canvas.alpha_composite(tree3, (460, ground_y - tree3.height + 6))

    # Grounded pixel torch (3x)
    ts = Image.open(TILES_DIR / "torch_wall_sheet.png").convert("RGBA")
    t0 = ts.crop((0, 0, ts.width // 3, ts.height))
    t3 = t0.resize((t0.width * 3, t0.height * 3), NEAREST)
    canvas.alpha_composite(t3, (356, ground_y - t3.height + 4))

    # Chest (3x)
    ch = Image.open(TILES_DIR / "chest_closed.png").convert("RGBA")
    ch3 = ch.resize((ch.width * 3, ch.height * 3), NEAREST)
    canvas.alpha_composite(ch3, (808, 348 - ch3.height + 4))

    # Campfire (3x)
    cf = Image.open(TILES_DIR / "campfire_sheet.png").convert("RGBA")
    cf0 = cf.crop((0, 0, cf.width // 3, cf.height))
    cf3 = cf0.resize((cf0.width * 3, cf0.height * 3), NEAREST)
    canvas.alpha_composite(cf3, (1080, ground_y - cf3.height + 6))

    # Hero (3x)
    hs = Image.open(ACTORS_DIR / "hero_sheet.png").convert("RGBA")
    h0 = hs.crop((0, 0, hs.width // 8, hs.height))
    h3 = h0.resize((h0.width * 3, h0.height * 3), NEAREST)
    canvas.alpha_composite(h3, (238, ground_y - h3.height + 4))

    # Slime (3x)
    ss = Image.open(ACTORS_DIR / "slime_sheet.png").convert("RGBA")
    s0 = ss.crop((0, 0, ss.width // 3, ss.height))
    s3 = s0.resize((s0.width * 3, s0.height * 3), NEAREST)
    canvas.alpha_composite(s3, (648, ground_y - s3.height + 4))

    # Skeleton (3x)
    ks = Image.open(ACTORS_DIR / "skeleton_sheet.png").convert("RGBA")
    k0 = ks.crop((0, 0, ks.width // 4, ks.height))
    k3 = k0.resize((k0.width * 3, k0.height * 3), NEAREST)
    canvas.alpha_composite(k3, (880, ground_y - k3.height + 4))

    # --- Mockup Redesigned Terraria Pixel HUD ---
    slot_tex = Image.open(UI_DIR / "t_slot.png").convert("RGBA")
    slot_sel_tex = Image.open(UI_DIR / "t_slot_selected.png").convert("RGBA")
    slot_sk_tex = Image.open(UI_DIR / "t_slot_skill.png").convert("RGBA")
    panel_tex = Image.open(UI_DIR / "t_panel.png").convert("RGBA")
    btn_tex = Image.open(UI_DIR / "t_btn.png").convert("RGBA")

    # Top-left hotbar
    hotbar_icons = ["ic_sword", "ic_staff", "ic_bow", "ic_potion", "ic_ward"]
    for i, ik in enumerate(hotbar_icons):
        sz = 54 if i == 0 else 48
        cx, cy = 38 + i * 54, 56
        box = draw_9patch_pil(slot_sel_tex if i == 0 else slot_tex, sz, sz, 6)
        canvas.alpha_composite(box, (cx - sz // 2, cy - sz // 2))
        ic = Image.open(UI_DIR / f"{ik}.png").convert("RGBA").resize((36, 36), NEAREST)
        canvas.alpha_composite(ic, (cx - 18, cy - 18))

    for j, sk in enumerate(["ic_dash", "ic_beam", "ic_whirl", "ic_parry"]):
        box = draw_9patch_pil(slot_sk_tex, 38, 38, 6)
        bx, by = 14 + j * 44, 90
        canvas.alpha_composite(box, (bx, by))
        ic = Image.open(UI_DIR / f"{sk}.png").convert("RGBA").resize((24, 24), NEAREST)
        canvas.alpha_composite(ic, (bx + 7, by + 7))

    # Top-center pixel banner panel
    banner = draw_9patch_pil(panel_tex, 388, 50, 8)
    canvas.alpha_composite(banner, (w // 2 - 194, 8))
    d = ImageDraw.Draw(canvas)
    d.rectangle((w // 2 - 152, 38, w // 2 + 152, 46), fill=(13, 11, 22, 255))
    d.rectangle((w // 2 - 151, 39, w // 2 - 50, 45), fill=(244, 180, 27, 255))
    hm = Image.open(UI_DIR / "t_hero_marker.png").convert("RGBA").resize((18, 18), NEAREST)
    sk_ic = Image.open(UI_DIR / "t_boss_skull.png").convert("RGBA").resize((18, 18), NEAREST)
    canvas.alpha_composite(hm, (w // 2 - 59, 33))
    canvas.alpha_composite(sk_ic, (w // 2 + 158, 33))

    # Top-right hearts, mana stars, coin, pixel buttons
    hf = Image.open(UI_DIR / "t_heart_full.png").convert("RGBA").resize((24, 24), NEAREST)
    for i in range(5):
        canvas.alpha_composite(hf, (w - 14 - (5 - i) * 26, 26))
    mf = Image.open(UI_DIR / "t_mana_full.png").convert("RGBA").resize((22, 22), NEAREST)
    for i in range(5):
        canvas.alpha_composite(mf, (w - 14 - (5 - i) * 24, 56))
    coin = Image.open(UI_DIR / "t_coin.png").convert("RGBA").resize((20, 20), NEAREST)
    canvas.alpha_composite(coin, (w - 64, 82))
    canvas.alpha_composite(draw_9patch_pil(btn_tex, 76, 26, 6), (w - 172, 108))
    canvas.alpha_composite(draw_9patch_pil(btn_tex, 76, 26, 6), (w - 90, 108))

    canvas.save(SCRATCH_DIR / "terraria_pixel_scene_preview.png")


def _binarize_outline(img: Image.Image, color: Tuple[int, int, int, int] = DARK_INK) -> Image.Image:
    """Enforce strictly binary alpha {0,255} and add a crisp 1px dark outline."""
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    op = arr[:, :, 3] >= 128
    arr[~op] = 0
    arr[op, 3] = 255
    return add_1px_outline(Image.fromarray(arr, mode="RGBA"), color)


def _enforce_binary_alpha(img: Image.Image, thresh: int = 128) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    op = arr[:, :, 3] >= thresh
    out = np.zeros_like(arr)
    out[op, :3] = arr[op, :3]
    out[op, 3] = 255
    return Image.fromarray(out, mode="RGBA")


def _fit_rgba_flat(
    raw_rgba: Image.Image,
    cw: int,
    ch: int,
    n_colors: int = 20,
    align_bottom: bool = True,
    bottom_pad: int = 1,
    margin: int = 1,
) -> Image.Image:
    """Crop tight, BOX downsample, flat MEDIANCUT quantize, binary alpha, optional 1px #120e1e safety rim."""
    sp = crop_tight(raw_rgba)
    max_w = max(1, cw - margin * 2)
    max_h = max(1, ch - (bottom_pad + margin if align_bottom else margin * 2))
    scale = min(max_w / max(1, sp.width), max_h / max(1, sp.height))
    nw = max(1, int(round(sp.width * scale)))
    nh = max(1, int(round(sp.height * scale)))
    small = sp.resize((nw, nh), BOX)
    small = quantize_flat(small, n_colors=n_colors, alpha_thresh=128)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2
    py = (ch - bottom_pad - nh) if align_bottom else (ch - nh) // 2
    canvas.alpha_composite(small, (px, py))
    return _enforce_binary_alpha(canvas)


def _recolor_hsv(img: Image.Image, hue_shift_deg: float = 0.0, sat_mult: float = 1.0, val_mult: float = 1.0) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    alpha = arr[:, :, 3]
    rgb = arr[:, :, :3] / 255.0
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    diff = mx - mn
    h = np.zeros_like(mx)
    m = diff > 1e-5
    rm = m & (mx == r)
    gm = m & (mx == g)
    bm = m & (mx == b)
    h[rm] = (60.0 * ((g[rm] - b[rm]) / diff[rm]) + 360.0) % 360.0
    h[gm] = (60.0 * ((b[gm] - r[gm]) / diff[gm]) + 120.0) % 360.0
    h[bm] = (60.0 * ((r[bm] - g[bm]) / diff[bm]) + 240.0) % 360.0
    s = np.where(mx > 1e-5, diff / np.maximum(mx, 1e-5), 0.0)
    v = mx

    h = (h + hue_shift_deg) % 360.0
    s = np.clip(s * sat_mult, 0.0, 1.0)
    v = np.clip(v * val_mult, 0.0, 1.0)

    c = v * s
    x = c * (1.0 - np.abs((h / 60.0) % 2.0 - 1.0))
    m_v = v - c
    ro = np.zeros_like(h); go = np.zeros_like(h); bo = np.zeros_like(h)
    idx = (h / 60.0).astype(np.int32) % 6
    ro = np.select([idx == 0, idx == 1, idx == 2, idx == 3, idx == 4, idx == 5], [c, x, 0, 0, x, c])
    go = np.select([idx == 0, idx == 1, idx == 2, idx == 3, idx == 4, idx == 5], [x, c, c, x, 0, 0])
    bo = np.select([idx == 0, idx == 1, idx == 2, idx == 3, idx == 4, idx == 5], [0, 0, x, c, c, x])

    out = np.zeros_like(arr, dtype=np.uint8)
    out[:, :, 0] = np.clip((ro + m_v) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 1] = np.clip((go + m_v) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip((bo + m_v) * 255.0, 0, 255).astype(np.uint8)
    out[:, :, 3] = np.where(alpha >= 128, 255, 0).astype(np.uint8)
    return Image.fromarray(out, mode="RGBA")


def _draw_thick_line(img: Image.Image, x0: int, y0: int, x1: int, y1: int, col: Tuple[int, int, int, int], width: int = 1) -> None:
    d = ImageDraw.Draw(img)
    d.line((x0, y0, x1, y1), fill=col, width=width)


def _paint_cerberus_frame(frame: int) -> Image.Image:
    """Handcrafted crisp 16-bit 3-headed ember hellhound facing right (76x58)."""
    im = Image.new("RGBA", (76, 58), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    bob = [0, -2, 1][frame]
    lunge = [0, 1, 3][frame]
    stride = [0, 4, -3][frame]

    fur_dk = (28, 22, 38, 255)
    fur_md = (46, 38, 60, 255)
    fur_hi = (78, 66, 98, 255)
    belly = (62, 38, 46, 255)
    brz_dk = (122, 72, 32, 255)
    brz_md = (196, 128, 52, 255)
    brz_hi = (242, 198, 96, 255)
    flm_dk = (196, 48, 28, 255)
    flm_md = (244, 114, 24, 255)
    flm_hi = (255, 206, 62, 255)
    flm_wh = (255, 246, 196, 255)
    fang = (242, 236, 228, 255)

    # Blazing whip tail arching on the left
    tail_wave = [0, -3, 2][frame]
    tail_pts = [(14, 30 + bob), (9, 25 + bob + tail_wave), (6, 18 + bob), (10, 11 + bob - tail_wave)]
    for i in range(len(tail_pts) - 1):
        _draw_thick_line(im, tail_pts[i][0], tail_pts[i][1], tail_pts[i + 1][0], tail_pts[i + 1][1], fur_dk, 4)
        _draw_thick_line(im, tail_pts[i][0], tail_pts[i][1], tail_pts[i + 1][0], tail_pts[i + 1][1], fur_md, 2)
    tx, ty = tail_pts[-1]
    d.polygon([(tx - 4, ty + 2), (tx - 1, ty - 7), (tx + 4, ty - 2), (tx + 1, ty + 3)], fill=flm_md)
    d.polygon([(tx - 2, ty + 1), (tx, ty - 4), (tx + 2, ty)], fill=flm_hi)

    # Back hind leg + front far leg
    d.rectangle((14 - stride // 2, 36 + bob, 20 - stride // 2, 50), fill=fur_dk)
    d.rectangle((16 - stride // 2, 50, 23 - stride // 2, 54), fill=fur_dk)
    d.rectangle((34 + stride // 2, 36 + bob, 40 + stride // 2, 50), fill=fur_dk)
    d.rectangle((36 + stride // 2, 50, 44 + stride // 2, 54), fill=fur_dk)

    # Muscular torso with lush organic fiery back mane
    d.ellipse((12, 22 + bob, 48, 43 + bob), fill=fur_md)
    d.ellipse((15, 21 + bob, 44, 33 + bob), fill=fur_hi)
    d.ellipse((18, 34 + bob, 44, 43 + bob), fill=belly)
    # Organic overlapping flame mane tufts along back
    mane = [
        (17, 23, 5, 6), (22, 21, 7, 9), (27, 20, 6, 8), (33, 19, 8, 11), (39, 20, 7, 9), (44, 22, 5, 7),
    ]
    for i, (mx, my, mw, mh) in enumerate(mane):
        fh = mh + ((i * 2 + frame) % 3) * 2
        d.polygon([(mx - mw, my + bob + 3), (mx - 1, my + bob - fh), (mx + mw // 2 + 1, my + bob + 3)], fill=flm_dk if i % 2 else flm_md)
        d.polygon([(mx - mw // 2, my + bob + 2), (mx, my + bob - fh + 4), (mx + mw // 2 - 1, my + bob + 2)], fill=flm_hi)
        if i in (1, 3):
            d.point((mx, my + bob - fh + 5), fill=flm_wh)

    # Foreground muscular legs + glowing claws
    hlx = 18 + stride // 2
    flx = 38 - stride // 2
    d.polygon([(hlx, 34 + bob), (hlx + 8, 34 + bob), (hlx + 6, 49), (hlx - 2, 49)], fill=fur_md)
    d.rectangle((hlx - 1, 35 + bob, hlx + 4, 42 + bob), fill=fur_hi)
    d.rectangle((hlx - 1, 49, hlx + 8, 55), fill=fur_md)
    d.rectangle((hlx + 7, 52, hlx + 9, 55), fill=flm_hi)
    d.polygon([(flx, 33 + bob), (flx + 9, 33 + bob), (flx + 8, 50), (flx + 1, 50)], fill=fur_md)
    d.rectangle((flx + 1, 34 + bob, flx + 6, 42 + bob), fill=fur_hi)
    d.rectangle((flx + 1, 50, flx + 11, 55), fill=fur_md)
    d.rectangle((flx + 9, 52, flx + 12, 55), fill=flm_hi)

    # Helper to draw one menacing ember wolf head facing right
    def draw_head(hx: int, hy: int, jaw_open: int, scale_big: bool = False) -> None:
        s = 1 if scale_big else 0
        # Neck + flame ruff
        d.polygon([(hx - 14, hy + 8), (hx - 4, hy - 3 - s), (hx + 2, hy + 5), (hx - 10, hy + 12)], fill=fur_md)
        d.polygon([(hx - 12, hy - 2), (hx - 6, hy - 9 - s), (hx - 2, hy - 2)], fill=flm_md)
        # Spiked antique-bronze collar
        d.rectangle((hx - 10, hy + 1, hx - 5, hy + 9), fill=brz_md)
        d.line((hx - 10, hy + 1, hx - 5, hy + 1), fill=brz_hi)
        d.line((hx - 10, hy + 9, hx - 5, hy + 9), fill=brz_dk)
        d.polygon([(hx - 9, hy + 1), (hx - 7, hy - 3), (hx - 5, hy + 1)], fill=brz_hi)
        d.polygon([(hx - 9, hy + 9), (hx - 7, hy + 12), (hx - 5, hy + 9)], fill=brz_hi)
        # Cranium & ears
        d.polygon([(hx - 5, hy - 5 - s), (hx - 3, hy - 11 - s), (hx + 1, hy - 5 - s)], fill=fur_md)
        d.polygon([(hx - 2, hy - 4 - s), (hx + 2, hy - 10 - s), (hx + 5, hy - 4 - s)], fill=fur_hi)
        d.ellipse((hx - 6, hy - 5 - s, hx + 8 + s, hy + 6 + s), fill=fur_md)
        d.ellipse((hx - 4, hy - 4 - s, hx + 5 + s, hy + 1), fill=fur_hi)
        # Upper snout
        d.polygon([(hx + 4, hy - 2), (hx + 15 + s, hy + 0), (hx + 15 + s, hy + 4), (hx + 4, hy + 4)], fill=fur_md)
        d.line((hx + 4, hy - 2, hx + 14 + s, hy), fill=fur_hi)
        # Lower jaw & open fiery maw
        jy = hy + 5 + jaw_open
        d.polygon([(hx + 3, hy + 3), (hx + 13 + s, hy + 4), (hx + 12 + s, jy + 3), (hx + 2, jy + 2)], fill=flm_dk)
        d.polygon([(hx + 2, jy), (hx + 14 + s, jy + 1), (hx + 12 + s, jy + 4), (hx + 1, jy + 3)], fill=fur_dk)
        # Sharp ivory fangs
        d.point((hx + 13 + s, hy + 4), fill=fang)
        d.point((hx + 10 + s, hy + 4), fill=fang)
        d.point((hx + 12 + s, jy), fill=fang)
        d.point((hx + 8 + s, jy), fill=fang)
        # Glowing ember eye + nose glint
        d.rectangle((hx + 3, hy - 1, hx + 6, hy + 1), fill=flm_md)
        d.point((hx + 5, hy), fill=flm_wh)
        d.point((hx + 14 + s, hy + 1), fill=flm_hi)

    # Back head (high snarl), lower head (low snap), middle head (main alpha — staggered cleanly!)
    draw_head(45 + lunge, 11 + bob - (1 if frame == 2 else 0), jaw_open=2 if frame != 1 else 1, scale_big=False)
    draw_head(53 + lunge, 31 + bob + (1 if frame == 2 else 0), jaw_open=1 if frame == 0 else 3, scale_big=False)
    draw_head(58 + lunge, 20 + bob, jaw_open=3 if frame == 2 else 2, scale_big=True)

    return _binarize_outline(im, DARK_INK)


def _paint_hades_frame(wraith_raw: Image.Image, frame: int) -> Image.Image:
    """Kitbash actors_2d_v2 wraith into obsidian-indigo Hades with spiked gold crown & upright cyan Bident."""
    # Deep purple-obsidian cloak shift
    purple_wraith = _recolor_hsv(wraith_raw, hue_shift_deg=78.0, sat_mult=0.78, val_mult=0.58)
    base = _fit_rgba_flat(purple_wraith, 68, 74, n_colors=18, align_bottom=True, bottom_pad=2, margin=4)

    bob = [0, -2, 1, -1][frame]
    # Shift slightly left so upright cyan Bident has plenty of room on the right
    canvas = Image.new("RGBA", (68, 74), (0, 0, 0, 0))
    canvas.alpha_composite(base, (-4, bob))
    d = ImageDraw.Draw(canvas)

    # Find top/center of hood for crown & glowing cyan eyes (hug hood brow cleanly with top margin!)
    bbox = base.getbbox()
    if bbox is not None:
        hx_c = (bbox[0] + bbox[2]) // 2 - 4 - 2
        hy_top = bbox[1] + bob
    else:
        hx_c, hy_top = 28, 12 + bob

    # Golden-iron spiked Hades crown hugging hood brow cleanly (zero top clipping!)
    gold_dk = (146, 98, 28, 255)
    gold_md = (232, 180, 56, 255)
    gold_hi = (255, 240, 148, 255)
    iron = (62, 54, 88, 255)
    cy = max(10, hy_top + 6)
    d.rectangle((hx_c - 8, cy + 2, hx_c + 8, cy + 5), fill=gold_md, outline=DARK_INK)
    d.line((hx_c - 7, cy + 4, hx_c + 7, cy + 4), fill=gold_dk)
    for sx, sh in [(-7, 5), (-3, 7), (0, 8), (3, 7), (7, 5)]:
        d.polygon([(hx_c + sx - 2, cy + 2), (hx_c + sx, cy + 2 - sh), (hx_c + sx + 2, cy + 2)], fill=gold_hi if sx == 0 else gold_md, outline=DARK_INK)
    d.rectangle((hx_c - 2, cy + 3, hx_c + 2, cy + 4), fill=(68, 232, 255, 255))
    d.point((hx_c, cy + 3), fill=(238, 255, 255, 255))

    # Crisp glowing cyan Hades eyes centered inside dark hood cavity
    ey = cy + 9
    hx_eye = hx_c + 2
    d.rectangle((hx_eye - 4, ey, hx_eye - 1, ey + 2), fill=(36, 204, 248, 255))
    d.point((hx_eye - 2, ey + 1), fill=(236, 255, 255, 255))
    d.rectangle((hx_eye + 2, ey, hx_eye + 5, ey + 2), fill=(36, 204, 248, 255))
    d.point((hx_eye + 3, ey + 1), fill=(236, 255, 255, 255))

    # Upright glowing cyan 2-pronged Bident held on right side
    bx = 53 + (2 if frame == 1 else (0 if frame != 2 else 3))
    by_top = 8 + bob + (3 if frame == 2 else (-2 if frame == 1 else 0))
    by_bot = 68 + bob
    shaft_dk = (28, 22, 46, 255)
    shaft_md = (72, 66, 108, 255)
    cy_dk = (16, 118, 178, 255)
    cy_md = (46, 222, 252, 255)
    cy_wh = (224, 255, 255, 255)

    # Obsidian-iron staff shaft
    d.rectangle((bx - 2, by_top + 16, bx + 2, min(72, by_bot)), fill=iron, outline=DARK_INK)
    d.line((bx - 1, by_top + 17, bx - 1, min(71, by_bot - 1)), fill=shaft_md)
    # Gold collar crosspiece
    d.rectangle((bx - 8, by_top + 14, bx + 8, by_top + 18), fill=gold_md, outline=DARK_INK)
    d.line((bx - 7, by_top + 15, bx + 7, by_top + 15), fill=gold_hi)
    # Twin razor-sharp cyan Bident prongs!
    d.polygon([(bx - 8, by_top + 14), (bx - 10, by_top + 6), (bx - 6, by_top - 2), (bx - 3, by_top + 7), (bx - 4, by_top + 14)], fill=cy_md, outline=DARK_INK)
    d.line((bx - 6, by_top + 1, bx - 6, by_top + 13), fill=cy_wh)
    d.polygon([(bx + 4, by_top + 14), (bx + 3, by_top + 7), (bx + 6, by_top - 2), (bx + 10, by_top + 6), (bx + 8, by_top + 14)], fill=cy_md, outline=DARK_INK)
    d.line((bx + 6, by_top + 1, bx + 6, by_top + 13), fill=cy_wh)
    # Small floating soul-flame sparks on cast/glow frames
    if frame in (1, 3):
        for sx, sy in [(bx - 11, by_top + 2), (bx + 11, by_top + 5), (bx, by_top + 6)]:
            d.rectangle((sx, sy, sx + 1, sy + 1), fill=cy_wh if frame == 1 else cy_md)

    return _binarize_outline(canvas, DARK_INK)


def _paint_erinys_frame(demon_raw: Image.Image, frame: int) -> Image.Image:
    """Kitbash side_bosses_weapons winged demon into dark-crimson/charcoal Night Fury Erinys with whip-blade."""
    # Shift toward deep dark-crimson & charcoal Night Fury tones
    darkened = _recolor_hsv(demon_raw, hue_shift_deg=-10.0, sat_mult=0.88, val_mult=0.72)
    base = _fit_rgba_flat(darkened, 68, 64, n_colors=20, align_bottom=True, bottom_pad=2, margin=2)

    bob = [-2, 0, 2, -1][frame]
    sy = [1.05, 1.0, 0.94, 1.02][frame]
    sx = [0.97, 1.0, 1.05, 1.03][frame]
    fr = pixelize_transform_frame(base, 68, 64, sx=sx, sy=sy, dx=-2, dy=bob, align_bottom=True, bottom_pad=2)

    # Paint curved blazing crimson whip-blade arc on right side (sweeping flame lash on frame 3!)
    d = ImageDraw.Draw(fr)
    if frame == 3:
        # Smooth curved whip-lash arc sweeping upward and forward
        pts = [(42, 37), (48, 30), (55, 24), (62, 26), (64, 34), (58, 43)]
        for i in range(len(pts) - 1):
            w_outer = 5 if i < 3 else 4
            _draw_thick_line(fr, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], (156, 22, 42, 255), w_outer)
            _draw_thick_line(fr, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], (244, 58, 68, 255), max(2, w_outer - 2))
            _draw_thick_line(fr, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1], (255, 226, 118, 255), 1)
    else:
        wy = [22, 28, 34][frame]
        mx, my = 52, (36 + wy) // 2 + bob - 4
        for p0, p1 in [((44, 36 + bob), (mx, my)), ((mx, my), (60, wy + bob))]:
            _draw_thick_line(fr, p0[0], p0[1], p1[0], p1[1], (156, 22, 42, 255), 4)
            _draw_thick_line(fr, p0[0], p0[1], p1[0], p1[1], (248, 72, 62, 255), 2)
        d.rectangle((59, wy + bob - 1, 61, wy + bob + 1), fill=(255, 228, 128, 255))

    return _binarize_outline(fr, DARK_INK)


def _paint_weapons_and_wings() -> dict[str, Image.Image]:
    """Handcraft crisp 16-bit Greek mythic weapons (28x28) and paired animated wing sheets (64x28)."""
    out: dict[str, Image.Image] = {}

    # 1) weapon_axe_minos.png (28x28): symmetric double-bladed bronze-gold Labrys battle axe
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Strong diagonal hardwood handle from bottom-left (4,24) to top-right (22,6)
    _draw_thick_line(im, 4, 24, 21, 7, (92, 54, 28, 255), 3)
    _draw_thick_line(im, 4, 24, 21, 7, (164, 108, 48, 255), 1)
    d.rectangle((2, 23, 5, 26), fill=(224, 174, 62, 255))
    # Upper-left curved Labrys crescent blade (symmetric perpendicular to handle!)
    left_blade = [(15, 11), (12, 5), (6, 3), (4, 8), (6, 13), (12, 14)]
    left_inner = [(14, 11), (11, 7), (7, 5), (6, 8), (8, 12), (12, 13)]
    d.polygon(left_blade, fill=(196, 128, 52, 255))
    d.polygon(left_inner, fill=(240, 188, 76, 255))
    d.line((6, 3, 4, 8), fill=(255, 246, 178, 255))
    d.line((4, 8, 6, 13), fill=(255, 232, 132, 255))
    # Lower-right mirrored curved Labrys crescent blade
    right_blade = [(17, 13), (23, 16), (25, 22), (20, 24), (15, 22), (14, 16)]
    right_inner = [(17, 14), (21, 17), (23, 21), (20, 22), (16, 20), (15, 16)]
    d.polygon(right_blade, fill=(196, 128, 52, 255))
    d.polygon(right_inner, fill=(240, 188, 76, 255))
    d.line((23, 16, 25, 22), fill=(255, 246, 178, 255))
    d.line((25, 22, 20, 24), fill=(255, 232, 132, 255))
    # Central bronze spear-tip spike & collar ring
    d.polygon([(19, 9), (24, 4), (18, 8)], fill=(238, 198, 96, 255))
    d.rectangle((14, 11, 18, 15), fill=(238, 182, 64, 255))
    d.point((16, 13), fill=(255, 250, 208, 255))
    out["weapon_axe_minos"] = _binarize_outline(im, DARK_INK)

    # 2) weapon_bident_hades.png (28x28): obsidian shaft + glowing cyan 2-pronged Bident
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    _draw_thick_line(im, 4, 24, 18, 10, (38, 32, 58, 255), 3)
    _draw_thick_line(im, 4, 24, 17, 11, (92, 82, 132, 255), 1)
    d.rectangle((3, 22, 6, 25), fill=(46, 222, 252, 255))
    # Ornate cross collar
    d.polygon([(13, 10), (17, 14), (19, 12), (15, 8)], fill=(232, 180, 56, 255))
    # Two diagonal cyan prongs
    _draw_thick_line(im, 15, 8, 22, 2, (16, 138, 206, 255), 3)
    _draw_thick_line(im, 16, 8, 23, 2, (62, 232, 255, 255), 2)
    d.point((23, 2), fill=(238, 255, 255, 255))
    _draw_thick_line(im, 19, 12, 25, 5, (16, 138, 206, 255), 3)
    _draw_thick_line(im, 19, 11, 25, 5, (62, 232, 255, 255), 2)
    d.point((25, 5), fill=(238, 255, 255, 255))
    out["weapon_bident_hades"] = _binarize_outline(im, DARK_INK)

    # 3) weapon_staff_medusa.png (28x28): emerald-jade serpent coiled staff + venom eye
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    _draw_thick_line(im, 4, 24, 18, 10, (34, 88, 52, 255), 3)
    _draw_thick_line(im, 4, 24, 17, 11, (68, 168, 92, 255), 1)
    # Coiled golden-jade serpent body
    for px_c, py_c in [(8, 20), (11, 17), (13, 14), (16, 11)]:
        d.rectangle((px_c - 1, py_c - 1, px_c + 1, py_c + 1), fill=(196, 168, 72, 255))
    # Wide fanged emerald viper head framing glowing venom gem
    d.polygon([(15, 9), (18, 3), (24, 4), (24, 10), (18, 12)], fill=(42, 136, 72, 255))
    d.polygon([(17, 8), (19, 4), (23, 5), (22, 9)], fill=(96, 214, 112, 255))
    d.rectangle((19, 6, 22, 8), fill=(168, 255, 84, 255))
    d.point((20, 7), fill=(255, 255, 220, 255))
    d.point((25, 7), fill=(238, 56, 72, 255))  # forked tongue tip
    d.point((26, 6), fill=(238, 56, 72, 255))
    out["weapon_staff_medusa"] = _binarize_outline(im, DARK_INK)

    # 4) weapon_staff_zeus.png (28x28): marble-gold staff + crackling sky-cyan lightning bolt
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    _draw_thick_line(im, 4, 24, 17, 11, (196, 198, 216, 255), 3)
    _draw_thick_line(im, 4, 24, 16, 12, (242, 244, 255, 255), 1)
    # Gold collar ring
    d.rectangle((13, 10, 18, 14), fill=(238, 186, 56, 255))
    d.line((13, 10, 18, 10), fill=(255, 244, 156, 255))
    # Crackling sky-cyan & gold lightning bolt finial
    bolt = [(20, 2), (16, 8), (21, 8), (18, 13), (25, 6), (20, 6), (23, 2)]
    d.polygon(bolt, fill=(58, 228, 255, 255))
    d.line((21, 3, 18, 8), fill=(242, 255, 255, 255))
    d.line((23, 6, 19, 11), fill=(255, 232, 112, 255))
    d.point((14, 5), fill=(156, 244, 255, 255))
    d.point((25, 11), fill=(156, 244, 255, 255))
    out["weapon_staff_zeus"] = _binarize_outline(im, DARK_INK)

    # 5) weapon_bow_apollo.png (28x28): radiant solar-gold bow + blazing sunburst string
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Curved solar-gold bow facing upper-right
    for t_i in range(26):
        t = (t_i / 25.0) * 2.0 - 1.0  # -1..1
        bx = int(round(19 - (t * t) * 11.0))
        by = int(round(14 + t * 11.0))
        col = (255, 242, 148, 255) if abs(t) < 0.35 else ((244, 180, 27, 255) if abs(t) < 0.78 else (244, 114, 24, 255))
        d.rectangle((bx - 1, by - 1, bx + 1, by + 1), fill=col)
    # Winged tips
    d.polygon([(8, 2), (5, 4), (9, 5)], fill=(255, 244, 168, 255))
    d.polygon([(8, 26), (5, 24), (9, 23)], fill=(255, 244, 168, 255))
    # Blazing sunburst string & center gem
    d.line((8, 3, 8, 25), fill=(255, 236, 136, 255))
    d.rectangle((18, 12, 21, 15), fill=(255, 132, 28, 255))
    d.point((19, 13), fill=(255, 252, 224, 255))
    out["weapon_bow_apollo"] = _binarize_outline(im, DARK_INK)

    # 6) weapon_bow_hydra.png (28x28): acid-emerald fang bow + dripping venom tips
    im = Image.new("RGBA", (28, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for t_i in range(26):
        t = (t_i / 25.0) * 2.0 - 1.0
        bx = int(round(19 - (t * t) * 11.0))
        by = int(round(14 + t * 11.0))
        col = (142, 236, 78, 255) if abs(t) < 0.35 else ((52, 168, 72, 255) if abs(t) < 0.78 else (32, 108, 56, 255))
        d.rectangle((bx - 1, by - 1, bx + 1, by + 1), fill=col)
    # Hooked ivory dragon-fang tips + venom drops
    d.polygon([(8, 2), (4, 3), (7, 6)], fill=(232, 228, 206, 255))
    d.polygon([(8, 26), (4, 25), (7, 22)], fill=(232, 228, 206, 255))
    d.point((4, 5), fill=(168, 255, 84, 255))
    d.point((4, 23), fill=(168, 255, 84, 255))
    d.line((8, 3, 8, 25), fill=(168, 255, 92, 255))
    d.rectangle((18, 12, 21, 15), fill=(168, 255, 84, 255))
    d.point((19, 13), fill=(255, 255, 216, 255))
    out["weapon_bow_hydra"] = _binarize_outline(im, DARK_INK)

    # 7) wings_icarus_sheet.png (2x 32x28) & wings_erinys_sheet.png (2x 32x28)
    def draw_wing_frame(spread_up: bool, palette: Tuple[Tuple[int, int, int, int], Tuple[int, int, int, int], Tuple[int, int, int, int], Tuple[int, int, int, int]]) -> Image.Image:
        c_dk, c_md, c_hi, c_trim = palette
        im_w = Image.new("RGBA", (32, 28), (0, 0, 0, 0))
        dw = ImageDraw.Draw(im_w)
        # Draw left wing mirrored to right around x=16 (attaches cleanly to hero back!)
        if spread_up:
            # Spread high & wide
            poly = [(15, 16), (11, 8), (3, 4), (2, 10), (4, 15), (6, 20), (11, 21), (15, 19)]
            feathers = [((3, 5), (14, 15)), ((3, 10), (14, 16)), ((5, 15), (14, 17)), ((7, 19), (14, 18))]
        else:
            # Tucked lower downward glide/downstroke
            poly = [(15, 11), (10, 11), (3, 14), (2, 20), (5, 24), (10, 24), (14, 20), (15, 16)]
            feathers = [((3, 14), (14, 13)), ((3, 19), (14, 16)), ((6, 23), (14, 18))]
        for side in (0, 1):
            pts = poly if side == 0 else [(31 - x, y) for x, y in poly]
            dw.polygon(pts, fill=c_md)
            # Inner highlight feather body
            in_pts = [(int(x + (15.5 - x) * 0.25), int(y + (15 - y) * 0.22)) for x, y in pts]
            dw.polygon(in_pts, fill=c_hi)
            # Top ridge gold/crimson trim
            r0, r1, r2 = pts[0], pts[1], pts[2]
            dw.line((r0[0], r0[1], r1[0], r1[1]), fill=c_trim, width=2)
            dw.line((r1[0], r1[1], r2[0], r2[1]), fill=c_trim, width=2)
            for p0, p1 in feathers:
                q0 = p0 if side == 0 else (31 - p0[0], p0[1])
                q1 = p1 if side == 0 else (31 - p1[0], p1[1])
                dw.line((q0[0], q0[1], q1[0], q1[1]), fill=c_dk, width=1)
        return _binarize_outline(im_w, DARK_INK)

    icarus_pal = (
        (178, 142, 74, 255),   # feather shadow gold-tan
        (232, 214, 178, 255),  # warm cream feather body
        (255, 252, 240, 255),  # radiant ivory feather highlight
        (248, 202, 68, 255),   # gilded gold wing leading ridge
    )
    erinys_pal = (
        (24, 14, 28, 255),     # obsidian feather shadow
        (78, 24, 42, 255),     # dark crimson-charcoal wing body
        (142, 34, 52, 255),    # glowing crimson feather highlight
        (244, 68, 62, 255),    # blazing scarlet leading ridge
    )
    out["wings_icarus_sheet"] = pack_strip([draw_wing_frame(True, icarus_pal), draw_wing_frame(False, icarus_pal)])
    out["wings_erinys_sheet"] = pack_strip([draw_wing_frame(True, erinys_pal), draw_wing_frame(False, erinys_pal)])

    return out


def _paint_armor_icon(kind: str) -> Image.Image:
    """Handcrafted crisp 20x20 16-bit Greek cuirass icons (bronze / gorgon / cerberus)."""
    im = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if kind == "bronze":
        dk, md, hi, trim, core = (118, 72, 28, 255), (198, 134, 54, 255), (244, 202, 92, 255), (255, 242, 168, 255), (218, 68, 52, 255)
    elif kind == "gorgon":
        dk, md, hi, trim, core = (22, 74, 48, 255), (46, 148, 86, 255), (112, 224, 118, 255), (222, 184, 72, 255), (168, 255, 84, 255)
    else:
        dk, md, hi, trim, core = (28, 22, 38, 255), (62, 46, 72, 255), (108, 82, 118, 255), (244, 114, 24, 255), (255, 212, 72, 255)

    # Pauldrons + hoplite torso cuirass silhouette
    d.polygon([(3, 4), (7, 2), (12, 2), (16, 4), (17, 9), (14, 10), (14, 16), (12, 18), (7, 18), (5, 16), (5, 10), (2, 9)], fill=md)
    # Shoulder rims & specular left sheen
    d.polygon([(3, 4), (7, 2), (7, 7), (3, 8)], fill=hi)
    d.polygon([(12, 2), (16, 4), (16, 8), (12, 7)], fill=dk)
    d.line((5, 10, 5, 16), fill=hi)
    d.line((14, 10, 14, 16), fill=dk)
    # Neck cutout
    d.rectangle((8, 2, 11, 4), fill=(0, 0, 0, 0))
    # Greek waist belt & emblem core
    d.rectangle((5, 13, 14, 15), fill=trim)
    d.line((5, 13, 14, 13), fill=dk)
    d.rectangle((8, 7, 11, 10), fill=core)
    d.point((9, 8), fill=(255, 252, 224, 255))
    # Skirt tassets
    d.rectangle((6, 16, 8, 17), fill=dk)
    d.rectangle((11, 16, 13, 17), fill=dk)
    return _binarize_outline(im, DARK_INK)


def build_greek_expansion_assets() -> None:
    """Generate all 33 new Greek Mythology x Emberwell PNGs (keeping existing 74 side PNGs untouched!)."""
    ensure_dirs()
    gb = Image.open(SRC_GREEK_BOSSES).convert("RGBA")
    av2 = Image.open(SRC_ACTORS_V2).convert("RGBA")
    pv2 = Image.open(SRC_PROPS_V2).convert("RGBA")
    sb = Image.open(SRC_SIDE_BOSSES).convert("RGBA")
    ui = Image.open(SRC_UI_KIT).convert("RGBA")

    print("[1/5] Slicing & animating 7 Greek Mythology enemy/boss sheets...")
    # Exact zero-overlap X bounds measured from greek_bosses_1 (1344x756) so zero axe/tail clipping!
    # Minotaur: x=35..487, Medusa: x=487..860, Hydra: x=860..1316
    mino_crop = gb.crop((35, 0, 487, gb.height)).convert("RGBA")
    med_crop = gb.crop((487, 0, 860, gb.height)).convert("RGBA")
    hyd_crop = gb.crop((860, 0, 1316, gb.height)).convert("RGBA")

    # 1. boss_minotaur_sheet.png (3 x 68x64 = 204x64)
    mino_raw = remove_white_bg_bfs(mino_crop, clear_enclosed_pure_white=True, enclosed_thresh=246)
    mino_px = _fit_rgba_flat(mino_raw, 68, 64, n_colors=24, align_bottom=True, bottom_pad=0, margin=1)
    pack_strip([
        pixelize_transform_frame(mino_px, 68, 64, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(mino_px, 68, 64, sx=1.03, sy=0.96, dx=1, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(mino_px, 68, 64, sx=0.98, sy=1.04, dy=-2, brightness=1.08, align_bottom=True, bottom_pad=0),
    ]).save(ACTORS_DIR / "boss_minotaur_sheet.png")

    # 2. boss_medusa_sheet.png (3 x 64x64 = 192x64)
    med_raw = remove_white_bg_bfs(med_crop, clear_enclosed_pure_white=True, enclosed_thresh=246)
    med_px = _fit_rgba_flat(med_raw, 64, 64, n_colors=24, align_bottom=True, bottom_pad=0, margin=1)
    med_flare = tint_adjust(med_px, brightness=1.14, tint=(0.94, 1.12, 1.06))
    pack_strip([
        pixelize_transform_frame(med_px, 64, 64, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(med_px, 64, 64, sx=1.03, sy=0.98, dx=1, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(med_flare, 64, 64, dy=-1, align_bottom=True, bottom_pad=0),
    ]).save(ACTORS_DIR / "boss_medusa_sheet.png")

    # 3. boss_hydra_sheet.png (3 x 76x68 = 228x68)
    hyd_raw = remove_white_bg_bfs(hyd_crop, clear_enclosed_pure_white=True, enclosed_thresh=246)
    hyd_px = _fit_rgba_flat(hyd_raw, 76, 68, n_colors=24, align_bottom=True, bottom_pad=0, margin=1)
    pack_strip([
        pixelize_transform_frame(hyd_px, 76, 68, dy=0, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(hyd_px, 76, 68, sx=1.03, sy=0.96, align_bottom=True, bottom_pad=0),
        pixelize_transform_frame(hyd_px, 76, 68, sx=1.04, sy=1.03, dx=2, dy=-1, brightness=1.08, align_bottom=True, bottom_pad=0),
    ]).save(ACTORS_DIR / "boss_hydra_sheet.png")

    # 4. boss_cerberus_sheet.png (3 x 76x58 = 228x58)
    pack_strip([_paint_cerberus_frame(i) for i in range(3)]).save(ACTORS_DIR / "boss_cerberus_sheet.png")

    # 5. boss_hades_sheet.png (4 x 68x74 = 272x74)
    wraith_raw = remove_white_bg_bfs(split_grid_cell(av2, 4, 2, 0, 1))
    pack_strip([_paint_hades_frame(wraith_raw, i) for i in range(4)]).save(ACTORS_DIR / "boss_hades_sheet.png")

    # 6. boss_erinys_sheet.png (4 x 68x64 = 272x64)
    demon_raw = remove_white_bg_bfs(split_grid_cell(sb, 3, 3, 2, 0), clear_enclosed_pure_white=True, enclosed_thresh=246)
    pack_strip([_paint_erinys_frame(demon_raw, i) for i in range(4)]).save(ACTORS_DIR / "boss_erinys_sheet.png")

    # 7. night_wisp_sheet.png (3 x 32x36 = 96x36)
    wisp_raw = _recolor_hsv(wraith_raw, hue_shift_deg=92.0, sat_mult=1.18, val_mult=1.08)
    wisp_px = _fit_rgba_flat(wisp_raw, 32, 36, n_colors=16, align_bottom=False, margin=3)
    # Warm golden ember lantern eye glow inside wisp
    dw_arr = np.array(wisp_px, dtype=np.uint8)
    eye_m = (dw_arr[:, :, 3] > 0) & (dw_arr[:, :, 0] > 180) & (dw_arr[:, :, 1] > 160) & (dw_arr[:, :, 2] > 180)
    dw_arr[eye_m, :3] = (255, 224, 96)
    wisp_px = Image.fromarray(dw_arr, mode="RGBA")
    pack_strip([
        pixelize_transform_frame(wisp_px, 32, 36, align_bottom=False, dy=0),
        pixelize_transform_frame(wisp_px, 32, 36, align_bottom=False, dy=-2, brightness=1.12),
        pixelize_transform_frame(wisp_px, 32, 36, align_bottom=False, dy=2, brightness=0.94),
    ]).save(ACTORS_DIR / "night_wisp_sheet.png")

    print("[2/5] Painting 6 mythic weapons & 2 animated wing sheets...")
    weapons = _paint_weapons_and_wings()
    for name, im in weapons.items():
        im.save(WEAPONS_DIR / f"{name}.png")

    print("[3/5] Crafting Forge, Night Altar & Sky-Island Chests...")
    # prop_forge_sheet.png (3 x 36x32 = 108x32): brazier left + handcrafted iron anvil right
    brazier_raw = remove_white_bg_bfs(split_grid_cell(pv2, 4, 3, 2, 1))
    brazier_px = _fit_rgba_flat(brazier_raw, 22, 28, n_colors=16, align_bottom=True, bottom_pad=0, margin=0)
    forge_frames = []
    for f in range(3):
        fc = Image.new("RGBA", (36, 32), (0, 0, 0, 0))
        bz_f = pixelize_transform_frame(brazier_px, 22, 28, sy=[1.0, 1.05, 0.96][f], brightness=[1.0, 1.12, 0.94][f], align_bottom=True, bottom_pad=0)
        fc.alpha_composite(bz_f, (1, 4))
        # Crisp pixel blacksmith anvil on right (x=21..34, y=20..31)
        da = ImageDraw.Draw(fc)
        da.polygon([(21, 22), (34, 22), (32, 25), (29, 25), (29, 28), (32, 30), (22, 30), (25, 28), (25, 25), (22, 24)], fill=(78, 76, 98, 255))
        da.line((21, 22, 34, 22), fill=(182, 188, 214, 255))
        da.rectangle((25, 25, 29, 28), fill=(52, 50, 72, 255))
        # Glowing hot bronze bar resting on top of anvil
        da.rectangle((25, 20, 30, 21), fill=(255, [156, 204, 178][f], 48, 255))
        forge_frames.append(_binarize_outline(fc, DARK_INK))
    pack_strip(forge_frames).save(TILES_DIR / "prop_forge_sheet.png")

    # prop_night_altar_sheet.png (2 x 32x40 = 64x40): Greek Ω basin dormant / blazing purple-crimson night flame
    basin_raw = remove_white_bg_bfs(split_grid_cell(pv2, 4, 3, 0, 1))
    basin_dormant = tint_adjust(_fit_rgba_flat(basin_raw, 32, 26, n_colors=14, align_bottom=True, bottom_pad=0, margin=1), brightness=0.62, saturation=0.22)
    f0_altar = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    f0_altar.alpha_composite(basin_dormant, (0, 14))
    f0_altar = _binarize_outline(f0_altar, DARK_INK)

    f1_altar = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    basin_lit = _recolor_hsv(_fit_rgba_flat(basin_raw, 32, 26, n_colors=16, align_bottom=True, bottom_pad=0, margin=1), hue_shift_deg=86.0, sat_mult=1.22, val_mult=1.08)
    f1_altar.alpha_composite(basin_lit, (0, 14))
    df = ImageDraw.Draw(f1_altar)
    # Blazing purple-crimson night flame pillar rising out of Ω basin!
    df.polygon([(8, 20), (12, 6), (16, 2), (20, 7), (24, 20)], fill=(158, 36, 128, 255))
    df.polygon([(11, 20), (13, 10), (16, 5), (19, 10), (21, 20)], fill=(238, 72, 168, 255))
    df.polygon([(13, 20), (16, 10), (19, 20)], fill=(255, 224, 250, 255))
    df.rectangle((7, 13, 8, 14), fill=(255, 198, 240, 255))
    df.rectangle((23, 10, 24, 11), fill=(228, 128, 255, 255))
    f1_altar = _binarize_outline(f1_altar, DARK_INK)
    pack_strip([f0_altar, f1_altar]).save(TILES_DIR / "prop_night_altar_sheet.png")

    # chest_sky_closed.png & chest_sky_open.png (20x18): gilded gold & sky-cyan Sky-Island chests
    def make_sky_chest(col: int) -> Image.Image:
        raw = remove_white_bg_bfs(split_grid_cell(pv2, 4, 3, col, 0))
        arr = np.array(raw, dtype=np.int16)
        r, g, b, a = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2], arr[:, :, 3]
        # Shift dark brown wooden planks into radiant sky-cyan crystal wood while keeping bright gold trim!
        is_wood = (a > 0) & (r > b + 20) & (g < 155) & (r < 190)
        shifted = arr.copy()
        shifted[is_wood, 0] = np.clip(b[is_wood] + 22, 0, 255)
        shifted[is_wood, 1] = np.clip(g[is_wood] + 68, 0, 255)
        shifted[is_wood, 2] = np.clip(r[is_wood] + 82, 0, 255)
        out_c = _fit_rgba_flat(Image.fromarray(shifted.astype(np.uint8), mode="RGBA"), 20, 18, n_colors=18, align_bottom=True, bottom_pad=0, margin=0)
        return _enforce_binary_alpha(out_c)

    make_sky_chest(2).save(TILES_DIR / "chest_sky_closed.png")
    make_sky_chest(3).save(TILES_DIR / "chest_sky_open.png")

    print("[4/5] Building 14 crisp 20x20 UI gear icons...")
    for wkey in ("axe_minos", "bident_hades", "staff_medusa", "staff_zeus", "bow_apollo", "bow_hydra"):
        ic = _fit_rgba_flat(weapons[f"weapon_{wkey}"], 20, 20, n_colors=16, align_bottom=False, margin=1)
        ic.save(UI_DIR / f"ic_{wkey}.png")

    # ic_boots_hermes.png (from terraria_ui_kit col=0,row=3 -> bronze leather + golden wings!)
    boot_raw = remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 0, 3))
    barr = np.array(boot_raw, dtype=np.int16)
    br, bg, bb, ba = barr[:, :, 0], barr[:, :, 1], barr[:, :, 2], barr[:, :, 3]
    is_wing = (ba > 0) & (br > 175) & (bg > 205) & (bb > 215)
    is_boot = (ba > 0) & (bb > br + 25) & ~is_wing
    b_out = barr.copy()
    # Bronze leather boot
    b_out[is_boot, 0] = np.clip(bb[is_boot] * 0.92, 0, 255)
    b_out[is_boot, 1] = np.clip(bg[is_boot] * 0.62, 0, 255)
    b_out[is_boot, 2] = np.clip(br[is_boot] * 0.42 + 24, 0, 255)
    # Golden Hermes wings
    b_out[is_wing, 0] = 255
    b_out[is_wing, 1] = 224
    b_out[is_wing, 2] = 96
    _fit_rgba_flat(Image.fromarray(b_out.astype(np.uint8), mode="RGBA"), 20, 20, n_colors=14, align_bottom=False, margin=1).save(UI_DIR / "ic_boots_hermes.png")

    # ic_wings_icarus.png & ic_wings_erinys.png
    wi0 = weapons["wings_icarus_sheet"].crop((0, 0, 32, 28))
    we0 = weapons["wings_erinys_sheet"].crop((0, 0, 32, 28))
    _fit_rgba_flat(wi0, 20, 20, n_colors=14, align_bottom=False, margin=1).save(UI_DIR / "ic_wings_icarus.png")
    _fit_rgba_flat(we0, 20, 20, n_colors=14, align_bottom=False, margin=1).save(UI_DIR / "ic_wings_erinys.png")

    # ic_armor_bronze.png, ic_armor_gorgon.png, ic_armor_cerberus.png
    _paint_armor_icon("bronze").save(UI_DIR / "ic_armor_bronze.png")
    _paint_armor_icon("gorgon").save(UI_DIR / "ic_armor_gorgon.png")
    _paint_armor_icon("cerberus").save(UI_DIR / "ic_armor_cerberus.png")

    # ic_acc_aegis.png (from terraria_ui_kit col=2,row=2 shield, crisp gold/cyan rim)
    sh_raw = remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 2, 2))
    _fit_rgba_flat(sh_raw, 20, 20, n_colors=14, align_bottom=False, margin=1).save(UI_DIR / "ic_acc_aegis.png")

    # ic_acc_sundial.png (crisp radiant golden Apollo sundial medallion, 20x20!)
    sd = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
    ds = ImageDraw.Draw(sd)
    # 8 cardinal/diagonal golden sunburst rays
    ray_pts = [
        (9, 1, 10, 3), (9, 16, 10, 18), (1, 9, 3, 10), (16, 9, 18, 10),
        (3, 3, 4, 4), (15, 3, 16, 4), (3, 15, 4, 16), (15, 15, 16, 16),
    ]
    for x0, y0, x1, y1 in ray_pts:
        ds.rectangle((x0, y0, x1, y1), fill=(255, 224, 92, 255))
    # Bronze ring + radiant golden dial face + gnomon shadow triangle
    ds.ellipse((3, 3, 16, 16), fill=(184, 118, 42, 255))
    ds.ellipse((4, 4, 15, 15), fill=(244, 186, 56, 255))
    ds.ellipse((6, 6, 13, 13), fill=(36, 48, 86, 255))  # split night/day twilight dial
    ds.pieslice((6, 6, 13, 13), start=180, end=360, fill=(255, 240, 148, 255))
    # Crisp gnomon needle
    ds.line((9, 10, 12, 6), fill=(255, 255, 232, 255), width=1)
    ds.point((9, 10), fill=(255, 132, 32, 255))
    _binarize_outline(sd, DARK_INK).save(UI_DIR / "ic_acc_sundial.png")

    print("[5/5] Rendering Greek Mythology expansion QA contact sheet...")
    build_greek_expansion_contact_sheet()


def build_greek_expansion_contact_sheet() -> None:
    chk_a = (36, 32, 54, 255)
    chk_b = (48, 42, 72, 255)
    bg_dark = (14, 12, 24, 255)
    pad = 24
    cw = 1380

    def draw_chk(canvas: Image.Image, x: int, y: int, w: int, h: int, cell: int = 12) -> None:
        d = ImageDraw.Draw(canvas)
        for cy in range(0, h, cell):
            for cx in range(0, w, cell):
                col = chk_a if ((cx // cell + cy // cell) & 1) == 0 else chk_b
                d.rectangle([x + cx, y + cy, x + min(w, cx + cell) - 1, y + min(h, cy + cell) - 1], fill=col)

    entries = [
        # Actors (2x NEAREST)
        ("boss_minotaur (204x64)", ACTORS_DIR / "boss_minotaur_sheet.png", 2),
        ("boss_medusa (192x64)", ACTORS_DIR / "boss_medusa_sheet.png", 2),
        ("boss_hydra (228x68)", ACTORS_DIR / "boss_hydra_sheet.png", 2),
        ("boss_cerberus (228x58)", ACTORS_DIR / "boss_cerberus_sheet.png", 2),
        ("boss_hades (272x74)", ACTORS_DIR / "boss_hades_sheet.png", 2),
        ("boss_erinys (272x64)", ACTORS_DIR / "boss_erinys_sheet.png", 2),
        ("night_wisp (96x36)", ACTORS_DIR / "night_wisp_sheet.png", 3),
        # Props (3x NEAREST)
        ("prop_forge (108x32)", TILES_DIR / "prop_forge_sheet.png", 3),
        ("prop_night_altar (64x40)", TILES_DIR / "prop_night_altar_sheet.png", 3),
        ("chest_sky_closed (20x18)", TILES_DIR / "chest_sky_closed.png", 3),
        ("chest_sky_open (20x18)", TILES_DIR / "chest_sky_open.png", 3),
        # Weapons & wings (3x NEAREST)
        ("weapon_axe_minos", WEAPONS_DIR / "weapon_axe_minos.png", 3),
        ("weapon_bident_hades", WEAPONS_DIR / "weapon_bident_hades.png", 3),
        ("weapon_staff_medusa", WEAPONS_DIR / "weapon_staff_medusa.png", 3),
        ("weapon_staff_zeus", WEAPONS_DIR / "weapon_staff_zeus.png", 3),
        ("weapon_bow_apollo", WEAPONS_DIR / "weapon_bow_apollo.png", 3),
        ("weapon_bow_hydra", WEAPONS_DIR / "weapon_bow_hydra.png", 3),
        ("wings_icarus (64x28)", WEAPONS_DIR / "wings_icarus_sheet.png", 3),
        ("wings_erinys (64x28)", WEAPONS_DIR / "wings_erinys_sheet.png", 3),
        # 14 UI Icons (3x NEAREST)
        ("ic_axe_minos", UI_DIR / "ic_axe_minos.png", 3),
        ("ic_bident_hades", UI_DIR / "ic_bident_hades.png", 3),
        ("ic_staff_medusa", UI_DIR / "ic_staff_medusa.png", 3),
        ("ic_staff_zeus", UI_DIR / "ic_staff_zeus.png", 3),
        ("ic_bow_apollo", UI_DIR / "ic_bow_apollo.png", 3),
        ("ic_bow_hydra", UI_DIR / "ic_bow_hydra.png", 3),
        ("ic_boots_hermes", UI_DIR / "ic_boots_hermes.png", 3),
        ("ic_wings_icarus", UI_DIR / "ic_wings_icarus.png", 3),
        ("ic_wings_erinys", UI_DIR / "ic_wings_erinys.png", 3),
        ("ic_armor_bronze", UI_DIR / "ic_armor_bronze.png", 3),
        ("ic_armor_gorgon", UI_DIR / "ic_armor_gorgon.png", 3),
        ("ic_armor_cerberus", UI_DIR / "ic_armor_cerberus.png", 3),
        ("ic_acc_aegis", UI_DIR / "ic_acc_aegis.png", 3),
        ("ic_acc_sundial", UI_DIR / "ic_acc_sundial.png", 3),
    ]

    placements = []
    yc = pad + 34
    xc = pad
    rh = 0
    for label, path, sc in entries:
        im = Image.open(path).convert("RGBA")
        sw, sh = im.width * sc, im.height * sc
        bw = max(sw, 136)
        if xc + bw > cw - pad:
            xc = pad
            yc += rh + 32
            rh = 0
        placements.append((label, im, sw, sh, xc, yc))
        xc += bw + 16
        rh = max(rh, sh)
    yc += rh + pad + 18

    sheet = Image.new("RGBA", (cw, yc), bg_dark)
    d = ImageDraw.Draw(sheet)
    d.text((pad, 14), "GREEK MYTHOLOGY x EMBERWELL EXPANSION - 33 NEW PIXEL PNGs (NEAREST QA SHEET)", fill=(255, 232, 138, 255))

    for label, im, sw, sh, x, y in placements:
        draw_chk(sheet, x, y, sw, sh, 10)
        sheet.alpha_composite(im.resize((sw, sh), NEAREST), (x, y))
        d.rectangle([x - 1, y - 1, x + sw, y + sh], outline=(82, 88, 128, 255))
        d.text((x, y + sh + 4), label, fill=(216, 222, 240, 255))

    GREEK_SHEET_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(GREEK_SHEET_OUT, format="PNG")
    print("DONE! Greek QA contact sheet:", GREEK_SHEET_OUT)


def main() -> None:
    import sys
    if "--rebuild-all" in sys.argv:
        _rebuild_all_legacy()
    if "--greek-only" in sys.argv:
        build_greek_expansion_assets()
        return
    build_emberwell_v2_assets()
    build_greek_expansion_assets()


def _rebuild_all_legacy() -> None:
    ensure_dirs()
    print("[1/5] Pixelizing parallax backgrounds (320x180 flat retro)...")
    make_pixel_bg(SRC_BG_FOREST, 320, 180, 32).save(BG_DIR / "sky_twilight.png")
    make_pixel_bg(SRC_BG_UNDERGROUND, 320, 180, 28).save(BG_DIR / "sky_underground.png")
    make_pixel_bg(SRC_BG_UNDERWORLD, 320, 180, 28).save(BG_DIR / "sky_molten.png")
    make_pixel_atmo_layer(320, 180, "forest", 101).save(BG_DIR / "far_mountains.png")
    make_pixel_atmo_layer(320, 180, "forest", 202).save(BG_DIR / "mid_ruins.png")
    make_pixel_atmo_layer(320, 180, "cavern", 303).save(BG_DIR / "far_caverns.png")
    make_pixel_atmo_layer(320, 180, "molten", 404).save(BG_DIR / "mid_pillars.png")

    print("[2/5] Slicing & pixelizing 16x16 tiles and props...")
    tp = Image.open(SRC_TILES_PROPS).convert("RGBA")
    build_grass_top(split_grid_cell(tp, 4, 4, 0, 0)).save(TILES_DIR / "grass_top.png")
    extract_pixel_block(split_grid_cell(tp, 4, 4, 1, 0), 16, inset_x=0.14, inset_top=0.14, inset_bottom=0.14, n_colors=10, seamless_y=True).save(TILES_DIR / "dirt.png")
    draw_pixel_grass_tuft(0).save(TILES_DIR / "grass_decor_0.png")
    draw_pixel_grass_tuft(1).save(TILES_DIR / "grass_decor_1.png")

    mine_b = extract_pixel_block(split_grid_cell(tp, 4, 4, 2, 0), 16, n_colors=12, seamless_y=True)
    mine_b.save(TILES_DIR / "mine_top.png")
    tint_adjust(mine_b, brightness=0.78).save(TILES_DIR / "mine_body.png")

    cry_b = extract_pixel_block(split_grid_cell(tp, 4, 4, 3, 0), 16, n_colors=12, seamless_y=True)
    add_top_pixel_rim(cry_b, (108, 232, 255, 255), 1).save(TILES_DIR / "crystal_top.png")
    tint_adjust(cry_b, brightness=0.76).save(TILES_DIR / "crystal_body.png")

    brk_b = extract_pixel_block(split_grid_cell(tp, 4, 4, 0, 1), 16, n_colors=10, seamless_y=True)
    add_top_pixel_rim(brk_b, (152, 162, 192, 255), 1).save(TILES_DIR / "brick_top.png")
    tint_adjust(brk_b, brightness=0.78).save(TILES_DIR / "brick_body.png")

    mol_b = extract_pixel_block(split_grid_cell(tp, 4, 4, 1, 1), 16, n_colors=12, seamless_y=True)
    add_top_pixel_rim(mol_b, (255, 164, 42, 255), 1).save(TILES_DIR / "molten_top.png")
    tint_adjust(mol_b, brightness=0.76).save(TILES_DIR / "molten_body.png")
    build_lava_strip(mol_b).save(TILES_DIR / "lava_sheet.png")

    build_platform_tile(split_grid_cell(tp, 4, 4, 2, 1), 16, 8).save(TILES_DIR / "platform_wood.png")
    build_platform_tile(split_grid_cell(tp, 4, 4, 3, 1), 16, 8).save(TILES_DIR / "platform_stone.png")
    draw_pixel_spikes().save(TILES_DIR / "spikes.png")

    pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 0, 2), clear_enclosed_pure_white=True), 48, 64, n_colors=16, align_bottom=True, bottom_pad=0).save(TILES_DIR / "tree_prop.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 1, 2)), 24, 26, n_colors=14, align_bottom=True, bottom_pad=0).save(TILES_DIR / "crystal_prop.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 2, 2)), 24, 56, n_colors=10, align_bottom=True, bottom_pad=0).save(TILES_DIR / "pillar_prop.png")

    torch_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 3, 2)), 16, 28, n_colors=12, align_bottom=True, bottom_pad=0)
    pack_strip([
        pixelize_transform_frame(torch_px, 16, 28, sy=1.0, brightness=1.0),
        pixelize_transform_frame(torch_px, 16, 28, sy=1.05, brightness=1.14),
        pixelize_transform_frame(torch_px, 16, 28, sy=0.96, brightness=0.92),
    ]).save(TILES_DIR / "torch_wall_sheet.png")

    pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 0, 3)), 20, 18, n_colors=14, align_bottom=True, bottom_pad=0).save(TILES_DIR / "chest_closed.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 1, 3)), 20, 18, n_colors=16, align_bottom=True, bottom_pad=0).save(TILES_DIR / "chest_open.png")

    cf_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 2, 3)), 24, 20, n_colors=14, align_bottom=True, bottom_pad=0)
    pack_strip([
        pixelize_transform_frame(cf_px, 24, 20, sy=1.0, brightness=1.0),
        pixelize_transform_frame(cf_px, 24, 20, sy=1.06, brightness=1.16),
        pixelize_transform_frame(cf_px, 24, 20, sy=0.95, brightness=0.92),
    ]).save(TILES_DIR / "campfire_sheet.png")

    port_px = pixelize_fit(remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 3, 3)), 40, 48, n_colors=16, align_bottom=True, bottom_pad=0)
    tint_adjust(port_px, brightness=0.62, saturation=0.20).save(TILES_DIR / "portal_locked.png")
    pack_strip([
        pixelize_transform_frame(port_px, 40, 48, brightness=1.0),
        pixelize_transform_frame(port_px, 40, 48, brightness=1.12, tint=(0.94, 1.0, 1.08)),
        pixelize_transform_frame(port_px, 40, 48, brightness=1.04),
        pixelize_transform_frame(port_px, 40, 48, brightness=0.92, tint=(0.92, 0.96, 1.05)),
    ]).save(TILES_DIR / "portal_open_sheet.png")

    print("[3/5] Slicing & pixelizing actors, bosses, weapons & projectiles...")
    aw = Image.open(SRC_ACTORS_WEAPONS).convert("RGBA")
    hero_i = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 0, 0)), 28, 32, n_colors=18, align_bottom=True, bottom_pad=0)
    hero_r = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 1, 0)), 28, 32, n_colors=18, align_bottom=True, bottom_pad=0)
    slime_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 2, 0)), 22, 18, n_colors=12, align_bottom=True, bottom_pad=0)
    bat_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 3, 0)), 26, 20, n_colors=12, align_bottom=False)
    skel_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 0, 1), clear_enclosed_pure_white=True), 28, 32, n_colors=14, align_bottom=True, bottom_pad=0)
    cult_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 1, 1)), 28, 32, n_colors=14, align_bottom=True, bottom_pad=0)
    brute_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 2, 1), clear_enclosed_pure_white=True), 34, 36, n_colors=16, align_bottom=True, bottom_pad=0)
    bslime_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 3, 1)), 48, 44, n_colors=18, align_bottom=True, bottom_pad=0)
    bdemon_p = pixelize_fit(remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 0, 2)), 56, 56, n_colors=18, align_bottom=False)

    pack_strip([
        pixelize_transform_frame(hero_i, 28, 32, dy=0),
        pixelize_transform_frame(hero_i, 28, 32, sy=0.96, dy=0),
        pixelize_transform_frame(hero_r, 28, 32, dy=0),
        pixelize_transform_frame(hero_i, 28, 32, dy=-1),
        pixelize_transform_frame(hero_r, 28, 32, sx=1.04, sy=0.96, dy=0),
        pixelize_transform_frame(hero_r, 28, 32, dy=-2),
        pixelize_transform_frame(hero_r, 28, 32, dy=-2),
        pixelize_transform_frame(hero_i, 28, 32, brightness=1.08, outline_color=(72, 232, 255, 255)),
    ]).save(ACTORS_DIR / "hero_sheet.png")

    pack_strip([
        pixelize_transform_frame(slime_p, 22, 18),
        pixelize_transform_frame(slime_p, 22, 18, sx=1.10, sy=0.86),
        pixelize_transform_frame(slime_p, 22, 18, sx=0.90, sy=1.10, dy=-1),
    ]).save(ACTORS_DIR / "slime_sheet.png")

    pack_strip([
        pixelize_transform_frame(bat_p, 26, 20, align_bottom=False, dy=-1),
        pixelize_transform_frame(bat_p, 26, 20, sy=0.86, align_bottom=False, dy=1),
        pixelize_transform_frame(bat_p, 26, 20, align_bottom=False, dy=2),
    ]).save(ACTORS_DIR / "bat_sheet.png")

    pack_strip([
        pixelize_transform_frame(skel_p, 28, 32),
        pixelize_transform_frame(skel_p, 28, 32, sy=0.96),
        pixelize_transform_frame(skel_p, 28, 32, dy=-1),
        pixelize_transform_frame(skel_p, 28, 32, sx=1.04, sy=0.96),
    ]).save(ACTORS_DIR / "skeleton_sheet.png")

    pack_strip([
        pixelize_transform_frame(cult_p, 28, 32, align_bottom=False, dy=0),
        pixelize_transform_frame(cult_p, 28, 32, align_bottom=False, dy=-2, brightness=1.08),
        pixelize_transform_frame(cult_p, 28, 32, align_bottom=False, dy=1),
    ]).save(ACTORS_DIR / "cultist_sheet.png")

    pack_strip([
        pixelize_transform_frame(brute_p, 34, 36),
        pixelize_transform_frame(brute_p, 34, 36, sx=1.05, sy=0.95),
        pixelize_transform_frame(brute_p, 34, 36, dy=-1),
    ]).save(ACTORS_DIR / "brute_sheet.png")

    pack_strip([
        pixelize_transform_frame(bslime_p, 48, 44),
        pixelize_transform_frame(bslime_p, 48, 44, sx=1.06, sy=0.90),
        pixelize_transform_frame(bslime_p, 48, 44, sx=0.94, sy=1.06, dy=-2),
    ]).save(ACTORS_DIR / "boss_slime_sheet.png")

    pack_strip([
        pixelize_transform_frame(bdemon_p, 56, 56, align_bottom=False, dy=0),
        pixelize_transform_frame(bdemon_p, 56, 56, align_bottom=False, dy=-2, brightness=1.10),
        pixelize_transform_frame(bdemon_p, 56, 56, align_bottom=False, dy=1),
        pixelize_transform_frame(bdemon_p, 56, 56, align_bottom=False, dy=-1, brightness=1.06),
    ]).save(ACTORS_DIR / "boss_demon_sheet.png")

    sw_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 1, 2))
    st_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 2, 2))
    bw_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 3, 2), clear_enclosed_pure_white=True)

    pixelize_fit(sw_raw, 24, 24, n_colors=12).save(WEAPONS_DIR / "weapon_sword.png")
    pixelize_fit(st_raw, 24, 24, n_colors=12).save(WEAPONS_DIR / "weapon_staff.png")
    pixelize_fit(bw_raw, 24, 24, n_colors=12).save(WEAPONS_DIR / "weapon_bow.png")

    beam_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 0, 3), min_rgb=226, max_sat=24, bright_cut=244)
    bolt_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 1, 3), min_rgb=226, max_sat=24, bright_cut=244)
    arr_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 2, 3), min_rgb=222, max_sat=28, bright_cut=243)
    orb_raw = remove_white_bg_bfs(split_grid_cell(aw, 4, 4, 3, 3), min_rgb=222, max_sat=28, bright_cut=243)

    pixelize_fit(beam_raw, 20, 20, n_colors=10).save(WEAPONS_DIR / "proj_sword_beam.png")
    pixelize_fit(bolt_raw, 20, 20, n_colors=10).save(WEAPONS_DIR / "proj_mana_bolt.png")
    pixelize_fit(arr_raw, 20, 20, n_colors=12).save(WEAPONS_DIR / "proj_fire_arrow.png")
    pixelize_fit(orb_raw, 20, 20, n_colors=12).save(WEAPONS_DIR / "proj_enemy_orb.png")

    print("[4/5] Slicing & pixelizing authentic Terraria UI kit...")
    ui = Image.open(SRC_UI_KIT).convert("RGBA")

    def make_ui_frame(col: int, row: int, tw: int, th: int, interior_a: int, n_col: int = 10, bright: float = 1.0) -> Image.Image:
        c = crop_tight(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, col, row)))
        small = c.resize((tw, th), BOX)
        if bright != 1.0:
            small = tint_adjust(small, brightness=bright)
        return quantize_keep_alpha(small, n_colors=n_col, interior_alpha=interior_a)

    make_ui_frame(0, 0, 24, 24, 212, 10).save(UI_DIR / "t_slot.png")
    make_ui_frame(1, 0, 24, 24, 228, 10).save(UI_DIR / "t_slot_selected.png")
    make_ui_frame(2, 0, 24, 24, 216, 10).save(UI_DIR / "t_slot_skill.png")
    btn_base = make_ui_frame(3, 0, 48, 20, 236, 10)
    btn_base.save(UI_DIR / "t_btn.png")
    btn_hover = tint_adjust(btn_base, brightness=1.18, tint=(1.04, 1.02, 0.96))
    btn_hover.save(UI_DIR / "t_btn_hover.png")
    make_ui_frame(0, 1, 48, 20, 244, 10).save(UI_DIR / "t_btn_primary.png")
    make_ui_frame(1, 1, 32, 32, 232, 12).save(UI_DIR / "t_panel.png")

    heart_full = pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 2, 1)), 18, 18, n_colors=10)
    heart_empty = make_dim_pixel_socket(heart_full)
    heart_full.save(UI_DIR / "t_heart_full.png")
    heart_empty.save(UI_DIR / "t_heart_empty.png")
    make_half_heart(heart_full, heart_empty).save(UI_DIR / "t_heart_half.png")

    mana_full = pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 3, 1)), 18, 18, n_colors=10)
    mana_full.save(UI_DIR / "t_mana_full.png")
    make_dim_pixel_socket(mana_full).save(UI_DIR / "t_mana_empty.png")

    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 0, 2)), 16, 16, n_colors=10).save(UI_DIR / "t_coin.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 1, 2)), 20, 20, n_colors=12).save(UI_DIR / "ic_potion.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 2, 2)), 20, 20, n_colors=12).save(UI_DIR / "ic_ward.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 3, 2)), 16, 16, n_colors=10).save(UI_DIR / "t_boss_skull.png")

    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 0, 3)), 20, 20, n_colors=12).save(UI_DIR / "ic_dash.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 1, 3), clear_enclosed_pure_white=True), 20, 20, n_colors=10).save(UI_DIR / "ic_whirl.png")
    pixelize_fit(remove_white_bg_bfs(split_grid_cell(ui, 4, 4, 2, 3), clear_enclosed_pure_white=True), 20, 20, n_colors=12).save(UI_DIR / "ic_parry.png")

    pixelize_fit(sw_raw, 20, 20, n_colors=12).save(UI_DIR / "ic_sword.png")
    pixelize_fit(st_raw, 20, 20, n_colors=12).save(UI_DIR / "ic_staff.png")
    pixelize_fit(bw_raw, 20, 20, n_colors=12).save(UI_DIR / "ic_bow.png")
    pixelize_fit(beam_raw, 20, 20, n_colors=10).save(UI_DIR / "ic_beam.png")
    make_hero_marker(hero_i).save(UI_DIR / "t_hero_marker.png")

    print("[5/5] Rendering QA contact sheet & 3x scene mockup...")
    build_contact_sheet()
    build_scene_preview()
    print("DONE! Contact sheet:", SCRATCH_DIR / "terraria_pixel_contact_sheet.png")
    print("DONE! Scene preview:", SCRATCH_DIR / "terraria_pixel_scene_preview.png")


if __name__ == "__main__":
    main()

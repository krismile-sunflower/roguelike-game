"""Process the 7 AI-generated side-scroller art sheets into assets/art/side/.

Runs border-seeded BFS background removal, 2-pass white-halo defringing,
tight bounding-box cropping, seamless parallax crossfading, procedural
frame animation strips, and outputs two visual QA preview PNGs in scratch/.
"""

from __future__ import annotations

import math
import os
from collections import deque
from pathlib import Path
from typing import Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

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

SRC_BG_FOREST = ART_SRC / "side_bg_forest_1798475311837.jpg"
SRC_BG_CAVERN = ART_SRC / "side_bg_cavern_1798475385866.jpg"
SRC_BG_MOLTEN = ART_SRC / "side_bg_molten_1798475502516.jpg"
SRC_TILES_PROPS = ART_SRC / "side_tiles_props_1798475547988.jpg"
SRC_ACTORS = ART_SRC / "side_actors_hero_enemies_1798475593311.jpg"
SRC_BOSSES_WEAPONS = ART_SRC / "side_bosses_weapons_1798475624714.jpg"
SRC_UI_ICONS = ART_SRC / "side_ui_icons_1798475653824.jpg"

RESAMPLE = Image.Resampling.LANCZOS


def ensure_dirs() -> None:
    for d in (BG_DIR, TILES_DIR, ACTORS_DIR, WEAPONS_DIR, UI_DIR, SCRATCH_DIR):
        d.mkdir(parents=True, exist_ok=True)


def split_grid_cell(sheet: Image.Image, cols: int, rows: int, col: int, row: int, pad: int = 0) -> Image.Image:
    w, h = sheet.size
    cw = w / cols
    ch = h / rows
    x0 = max(0, int(round(col * cw)) - pad)
    y0 = max(0, int(round(row * ch)) - pad)
    x1 = min(w, int(round((col + 1) * cw)) + pad)
    y1 = min(h, int(round((row + 1) * ch)) + pad)
    return sheet.crop((x0, y0, x1, y1)).convert("RGBA")


def remove_white_bg_bfs(
    img: Image.Image,
    min_rgb: int = 212,
    max_sat: int = 34,
    bright_cut: int = 238,
    clear_enclosed_pure_white: bool = False,
    enclosed_thresh: int = 244,
    defringe_passes: int = 2,
) -> Image.Image:
    """Remove white background using border-seeded BFS + white-halo defringing."""
    arr = np.array(img.convert("RGBA"), dtype=np.uint8)
    h, w, _ = arr.shape
    r = arr[:, :, 0].astype(np.int16)
    g = arr[:, :, 1].astype(np.int16)
    b = arr[:, :, 2].astype(np.int16)
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    sat = mx - mn
    lum = (r * 299 + g * 587 + b * 114) // 1000

    bg_candidate = ((mn >= min_rgb) & (sat <= max_sat)) | ((lum >= bright_cut) & (sat <= 48))

    visited = np.zeros((h, w), dtype=bool)
    q: deque[Tuple[int, int]] = deque()

    def push_if_bg(y: int, x: int) -> None:
        if not visited[y, x] and bg_candidate[y, x]:
            visited[y, x] = True
            q.append((y, x))

    for x in range(w):
        push_if_bg(0, x)
        push_if_bg(h - 1, x)
    for y in range(h):
        push_if_bg(y, 0)
        push_if_bg(y, w - 1)

    while q:
        cy, cx = q.popleft()
        if cy > 0:
            push_if_bg(cy - 1, cx)
        if cy + 1 < h:
            push_if_bg(cy + 1, cx)
        if cx > 0:
            push_if_bg(cy, cx - 1)
        if cx + 1 < w:
            push_if_bg(cy, cx + 1)

    # Clear connected background
    arr[visited, 3] = 0

    # Optional: clear pure flat enclosed background pockets (e.g. gaps in skeleton/bow/crossguard)
    if clear_enclosed_pure_white:
        pure_white = (mn >= enclosed_thresh) & (sat <= 12) & (arr[:, :, 3] > 0)
        # Only clear pixels that form a cluster of >= 4 or touch a 3x3 pure white core
        arr[pure_white, 3] = 0

    # Defringe white halo around edges touching transparency
    for p in range(defringe_passes):
        alpha = arr[:, :, 3]
        opaque = alpha > 0
        transparent = alpha == 0
        # 4-connected neighbors that are transparent
        touch_t = np.zeros((h, w), dtype=bool)
        touch_t[1:, :] |= transparent[:-1, :]
        touch_t[:-1, :] |= transparent[1:, :]
        touch_t[:, 1:] |= transparent[:, :-1]
        touch_t[:, :-1] |= transparent[:, 1:]
        edge = opaque & touch_t

        er = arr[:, :, 0].astype(np.float32)
        eg = arr[:, :, 1].astype(np.float32)
        eb = arr[:, :, 2].astype(np.float32)
        emx = np.maximum(np.maximum(er, eg), eb)
        emn = np.minimum(np.minimum(er, eg), eb)
        esat = emx - emn
        elum = 0.299 * er + 0.587 * eg + 0.114 * eb

        # Aggressive cut for very pale near-white fringe pixels
        hard_fringe = edge & (elum >= 198.0) & (esat <= 44.0)
        arr[hard_fringe, 3] = 0

        # Soften & darken remaining mildly bright edge pixels
        soft_fringe = edge & (arr[:, :, 3] > 0) & (elum >= 152.0) & (esat <= 58.0)
        if np.any(soft_fringe):
            factor = 0.62 if p == 0 else 0.72
            arr[soft_fringe, 0] = np.clip(er[soft_fringe] * factor, 0, 255).astype(np.uint8)
            arr[soft_fringe, 1] = np.clip(eg[soft_fringe] * factor, 0, 255).astype(np.uint8)
            arr[soft_fringe, 2] = np.clip(eb[soft_fringe] * factor, 0, 255).astype(np.uint8)
            arr[soft_fringe, 3] = np.clip(arr[soft_fringe, 3].astype(np.float32) * 0.72, 0, 255).astype(np.uint8)

    return Image.fromarray(arr, mode="RGBA")


def crop_tight(img: Image.Image, pad: int = 0) -> Image.Image:
    bbox = img.getbbox()
    if bbox is None:
        return img
    x0 = max(0, bbox[0] - pad)
    y0 = max(0, bbox[1] - pad)
    x1 = min(img.width, bbox[2] + pad)
    y1 = min(img.height, bbox[3] + pad)
    return img.crop((x0, y0, x1, y1))


def fit_on_canvas(
    sprite: Image.Image,
    cw: int,
    ch: int,
    align_bottom: bool = False,
    bottom_pad: int = 4,
    margin: int = 2,
) -> Image.Image:
    sprite = crop_tight(sprite)
    max_w = max(1, cw - margin * 2)
    max_h = max(1, ch - (bottom_pad + margin if align_bottom else margin * 2))
    scale = min(max_w / max(1, sprite.width), max_h / max(1, sprite.height))
    nw = max(1, int(round(sprite.width * scale)))
    nh = max(1, int(round(sprite.height * scale)))
    resized = sprite.resize((nw, nh), RESAMPLE)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    px = (cw - nw) // 2
    py = (ch - bottom_pad - nh) if align_bottom else (ch - nh) // 2
    canvas.alpha_composite(resized, (px, py))
    return canvas


def extract_solid_block(
    cell: Image.Image,
    out_size: int = 64,
    inset_x: float = 0.06,
    inset_top: float = 0.06,
    inset_bottom: float = 0.06,
    seamless_y: bool = False,
) -> Image.Image:
    """Extract an opaque square terrain tile with seamless crossfading."""
    cleaned = remove_white_bg_bfs(cell, min_rgb=220, max_sat=30, bright_cut=242, defringe_passes=1)
    bbox = cleaned.getbbox()
    if bbox is None:
        return cell.resize((out_size, out_size), RESAMPLE).convert("RGBA")
    x0, y0, x1, y1 = bbox
    bw, bh = x1 - x0, y1 - y0
    ix = int(round(bw * inset_x))
    it = int(round(bh * inset_top))
    ib = int(round(bh * inset_bottom))
    inner = cell.crop((x0 + ix, y0 + it, x1 - ix, y1 - ib)).convert("RGBA")
    tile = inner.resize((out_size, out_size), RESAMPLE)
    tile = seamless_horizontal_tile(tile, blend_px=8)
    if seamless_y:
        tile = seamless_vertical_tile(tile, blend_px=8)
    return tile


def seamless_vertical_tile(img: Image.Image, blend_px: int = 8) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    h = arr.shape[0]
    bp = min(blend_px, h // 4)
    if bp <= 0:
        return img
    top = arr[:bp, :, :].copy()
    bot = arr[h - bp :, :, :].copy()
    for i in range(bp):
        t = (i + 1) / float(bp + 1)
        w_edge = 0.5 * (1.0 - t)
        arr[i, :, :] = top[i, :, :] * (1.0 - w_edge) + bot[bp - 1 - i, :, :] * w_edge
        arr[h - 1 - i, :, :] = bot[bp - 1 - i, :, :] * (1.0 - w_edge) + top[i, :, :] * w_edge
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def seamless_horizontal_tile(img: Image.Image, blend_px: int = 6) -> Image.Image:
    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    w = arr.shape[1]
    bp = min(blend_px, w // 4)
    if bp <= 0:
        return img
    left = arr[:, :bp, :].copy()
    right = arr[:, w - bp :, :].copy()
    for i in range(bp):
        t = (i + 1) / float(bp + 1)
        # Blend left seam towards mirrored right edge and vice versa
        w_edge = 0.5 * (1.0 - t)
        arr[:, i, :] = left[:, i, :] * (1.0 - w_edge) + right[:, bp - 1 - i, :] * w_edge
        arr[:, w - 1 - i, :] = right[:, bp - 1 - i, :] * (1.0 - w_edge) + left[:, i, :] * w_edge
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def make_seamless_panorama(src_path: Path, out_w: int = 1280, out_h: int = 720, seam_w: int = 112) -> Image.Image:
    raw = Image.open(src_path).convert("RGBA")
    # Center-crop/scale to fill 1280x720 cleanly
    scale = max(out_w / raw.width, out_h / raw.height)
    nw = int(round(raw.width * scale))
    nh = int(round(raw.height * scale))
    img = raw.resize((nw, nh), RESAMPLE)
    cx = (nw - out_w) // 2
    cy = (nh - out_h) // 2
    img = img.crop((cx, cy, cx + out_w, cy + out_h))

    # Smooth horizontal wrap crossfade via half-shift + cosine blend
    arr = np.array(img, dtype=np.float32)
    shifted = np.roll(arr, out_w // 2, axis=1)
    # Blend shifted seam region across the center using cosine ramp
    half = out_w // 2
    mask = np.zeros((1, out_w, 1), dtype=np.float32)
    for i in range(seam_w):
        t = i / float(max(seam_w - 1, 1))
        w_val = 0.5 * (1.0 - math.cos(math.pi * t))
        idx_l = half - seam_w + i
        idx_r = half + seam_w - 1 - i
        if 0 <= idx_l < out_w:
            mask[0, idx_l, 0] = w_val
        if 0 <= idx_r < out_w:
            mask[0, idx_r, 0] = w_val
    # Keep only the edge wrap zone smooth by blending arr (original edges) over shifted center?
    # Actually simplest zero-seam wrap: fade original right seam into original left seam using cosine ramp!
    out = arr.copy()
    for i in range(seam_w):
        t = i / float(max(seam_w - 1, 1))
        alpha = 0.5 * (1.0 + math.cos(math.pi * t))  # 1 at edge, 0 at seam_w
        out[:, i, :] = arr[:, i, :] * (1.0 - alpha * 0.5) + arr[:, out_w - 1 - i, :] * (alpha * 0.5)
        out[:, out_w - 1 - i, :] = arr[:, out_w - 1 - i, :] * (1.0 - alpha * 0.5) + arr[:, i, :] * (alpha * 0.5)
    # Also roll slightly? No, mirror-blended edges match identically at x=0 and x=out_w-1!
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), mode="RGBA")


def make_atmosphere_layer(
    out_w: int,
    out_h: int,
    kind: str,
    seed: int,
) -> Image.Image:
    """Create a subtle seamless transparent parallax depth layer (mist/spores/embers)."""
    rng = np.random.default_rng(seed)
    canvas = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)

    if kind == "mist_twilight":
        # Soft drifting violet/amber mist wisps in lower half + subtle stars/fireflies
        for i in range(18):
            cx = int(rng.integers(0, out_w))
            cy = int(rng.integers(int(out_h * 0.42), int(out_h * 0.88)))
            rx = int(rng.integers(90, 220))
            ry = int(rng.integers(18, 42))
            col = (145, 118, 198, int(rng.integers(16, 30))) if i % 3 else (244, 168, 118, int(rng.integers(12, 24)))
            for off_x in (-out_w, 0, out_w):
                draw.ellipse((cx + off_x - rx, cy - ry, cx + off_x + rx, cy + ry), fill=col)
        canvas = canvas.filter(ImageFilter.GaussianBlur(radius=18))
        draw = ImageDraw.Draw(canvas)
        for _ in range(28):
            px = int(rng.integers(8, out_w - 8))
            py = int(rng.integers(int(out_h * 0.28), int(out_h * 0.82)))
            rad = int(rng.integers(1, 3))
            draw.ellipse((px - rad, py - rad, px + rad, py + rad), fill=(255, 232, 152, int(rng.integers(70, 145))))
    elif kind == "spores_cavern":
        for i in range(16):
            cx = int(rng.integers(0, out_w))
            cy = int(rng.integers(int(out_h * 0.35), int(out_h * 0.90)))
            rx = int(rng.integers(100, 230))
            ry = int(rng.integers(20, 48))
            col = (68, 145, 196, int(rng.integers(14, 26)))
            for off_x in (-out_w, 0, out_w):
                draw.ellipse((cx + off_x - rx, cy - ry, cx + off_x + rx, cy + ry), fill=col)
        canvas = canvas.filter(ImageFilter.GaussianBlur(radius=20))
        draw = ImageDraw.Draw(canvas)
        for i in range(36):
            px = int(rng.integers(8, out_w - 8))
            py = int(rng.integers(int(out_h * 0.14), int(out_h * 0.86)))
            rad = int(rng.integers(1, 3))
            c = (118, 240, 255, int(rng.integers(60, 140))) if i % 2 else (196, 134, 255, int(rng.integers(55, 130)))
            draw.ellipse((px - rad, py - rad, px + rad, py + rad), fill=c)
    else:  # embers_molten / haze
        for i in range(18):
            cx = int(rng.integers(0, out_w))
            cy = int(rng.integers(int(out_h * 0.36), int(out_h * 0.90)))
            rx = int(rng.integers(100, 220))
            ry = int(rng.integers(18, 44))
            col = (212, 82, 52, int(rng.integers(14, 28))) if i % 2 else (92, 42, 72, int(rng.integers(16, 30)))
            for off_x in (-out_w, 0, out_w):
                draw.ellipse((cx + off_x - rx, cy - ry, cx + off_x + rx, cy + ry), fill=col)
        canvas = canvas.filter(ImageFilter.GaussianBlur(radius=18))
        draw = ImageDraw.Draw(canvas)
        for _ in range(44):
            px = int(rng.integers(8, out_w - 8))
            py = int(rng.integers(int(out_h * 0.10), int(out_h * 0.88)))
            rad = int(rng.integers(1, 3))
            draw.ellipse((px - rad, py - rad, px + rad, py + rad), fill=(255, 178, 72, int(rng.integers(85, 175))))
    return canvas


def tint_adjust(img: Image.Image, brightness: float = 1.0, saturation: float = 1.0, tint: Tuple[float, float, float] | None = None) -> Image.Image:
    out = img.convert("RGBA")
    r, g, b, a = out.split()
    rgb = Image.merge("RGB", (r, g, b))
    if saturation != 1.0:
        rgb = ImageEnhance.Color(rgb).enhance(saturation)
    if brightness != 1.0:
        rgb = ImageEnhance.Brightness(rgb).enhance(brightness)
    if tint is not None:
        arr = np.array(rgb, dtype=np.float32)
        arr[:, :, 0] *= tint[0]
        arr[:, :, 1] *= tint[1]
        arr[:, :, 2] *= tint[2]
        rgb = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGB")
    rr, gg, bb = rgb.split()
    return Image.merge("RGBA", (rr, gg, bb, a))


def add_top_rim_glow(tile: Image.Image, color: Tuple[int, int, int], height_px: int = 8, strength: float = 0.55) -> Image.Image:
    arr = np.array(tile.convert("RGBA"), dtype=np.float32)
    for y in range(min(height_px, arr.shape[0])):
        w_val = strength * ((1.0 - y / float(height_px)) ** 1.4)
        for c in range(3):
            arr[y, :, c] = arr[y, :, c] * (1.0 - w_val) + color[c] * w_val
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def add_radial_glow(canvas: Image.Image, center: Tuple[int, int], radius: int, color: Tuple[int, int, int], alpha_max: int) -> Image.Image:
    w, h = canvas.size
    yy, xx = np.mgrid[0:h, 0:w]
    dist = np.sqrt((xx - center[0]) ** 2 + (yy - center[1]) ** 2)
    t = np.clip(1.0 - dist / max(1.0, float(radius)), 0.0, 1.0)
    a = (t * t * t * alpha_max).astype(np.uint8)
    glow = np.zeros((h, w, 4), dtype=np.uint8)
    glow[:, :, 0] = color[0]
    glow[:, :, 1] = color[1]
    glow[:, :, 2] = color[2]
    glow[:, :, 3] = a
    glow_img = Image.fromarray(glow, mode="RGBA")
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    out.alpha_composite(glow_img)
    out.alpha_composite(canvas)
    return out


def make_transform_frame(
    sprite: Image.Image,
    fw: int,
    fh: int,
    sx: float = 1.0,
    sy: float = 1.0,
    angle: float = 0.0,
    dx: int = 0,
    dy: int = 0,
    align_bottom: bool = True,
    bottom_pad: int = 4,
    margin: int = 4,
    brightness: float = 1.0,
    tint: Tuple[float, float, float] | None = None,
) -> Image.Image:
    base = crop_tight(sprite)
    if brightness != 1.0 or tint is not None:
        base = tint_adjust(base, brightness=brightness, tint=tint)

    max_w = max(1, fw - margin * 2 - 4)
    max_h = max(1, fh - (bottom_pad + margin + 4 if align_bottom else margin * 2 + 4))
    fit = min(max_w / max(1, base.width), max_h / max(1, base.height))
    nw = max(1, int(round(base.width * fit * sx)))
    nh = max(1, int(round(base.height * fit * sy)))
    scaled = base.resize((nw, nh), RESAMPLE)
    if abs(angle) > 0.1:
        scaled = scaled.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)
    canvas = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    px = (fw - scaled.width) // 2 + dx
    py = (fh - bottom_pad - scaled.height + dy) if align_bottom else ((fh - scaled.height) // 2 + dy)
    canvas.alpha_composite(scaled, (px, py))
    return canvas


def pack_strip(frames: list[Image.Image]) -> Image.Image:
    fw, fh = frames[0].size
    strip = Image.new("RGBA", (fw * len(frames), fh), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        strip.alpha_composite(fr, (i * fw, 0))
    return strip


def draw_grass_tuft(variant: int) -> Image.Image:
    img = Image.new("RGBA", (48, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    outline = (22, 24, 28, 255)
    dark = (48, 92, 46, 255)
    mid = (84, 138, 62, 255)
    hi = (138, 186, 86, 255)
    blades = (
        [(10, 31, 6, 17), (16, 31, 13, 12), (24, 31, 24, 9), (32, 31, 35, 13), (38, 31, 42, 18)]
        if variant == 0
        else [(8, 31, 5, 18), (15, 31, 12, 13), (22, 31, 20, 10), (29, 31, 31, 11), (36, 31, 41, 16)]
    )
    for bx0, by0, tx, ty in blades:
        draw.polygon([(bx0 - 3, by0), (tx, ty), (bx0 + 3, by0)], fill=dark, outline=outline)
        draw.polygon([(bx0 - 2, by0), (tx, ty + 2), (bx0 + 2, by0)], fill=mid)
        draw.line((bx0, by0 - 2, tx, ty + 4), fill=hi, width=1)
    if variant == 1:
        for fx, fy, col in [(17, 13, (242, 212, 118, 255)), (30, 12, (164, 224, 242, 255))]:
            draw.ellipse((fx - 3, fy - 3, fx + 3, fy + 3), fill=col, outline=outline)
            draw.point((fx, fy), fill=(255, 252, 232, 255))
    return img


def draw_spikes_tile() -> Image.Image:
    img = Image.new("RGBA", (64, 48), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    outline = (14, 11, 22, 255)
    for i in range(4):
        x0 = i * 16 + 1
        xm = x0 + 7
        x1 = x0 + 14
        top_y = 6 if (i % 2 == 0) else 10
        draw.polygon([(x0, 47), (xm, top_y), (x1, 47)], fill=(68, 74, 96, 255), outline=outline)
        draw.polygon([(x0 + 2, 46), (xm, top_y + 3), (xm, 46)], fill=(158, 168, 198, 255))
        draw.polygon([(xm, top_y + 3), (x1 - 2, 46), (xm, 46)], fill=(46, 50, 68, 255))
        draw.line((xm - 1, top_y + 2, x0 + 3, 45), fill=(224, 232, 250, 255), width=1)
    # Dark iron base rail
    draw.rectangle((0, 42, 63, 47), fill=(38, 36, 52, 255), outline=outline)
    return img


def build_lava_strip(molten_block: Image.Image) -> Image.Image:
    f0 = add_top_rim_glow(tint_adjust(molten_block, brightness=1.18, saturation=1.25), (255, 196, 68), 14, 0.72)
    shifted = Image.fromarray(np.roll(np.array(molten_block), 20, axis=1), mode="RGBA")
    f1 = add_top_rim_glow(tint_adjust(shifted, brightness=1.30, saturation=1.32), (255, 228, 112), 16, 0.80)
    return pack_strip([f0, f1])


def build_grass_top_tile(cell: Image.Image) -> Image.Image:
    """Keep overhanging emerald grass tips transparent on top, solid dirt below."""
    cleaned = remove_white_bg_bfs(cell, min_rgb=216, max_sat=30, bright_cut=240, defringe_passes=2)
    bbox = cleaned.getbbox()
    if bbox is None:
        return extract_solid_block(cell, 64)
    x0, y0, x1, y1 = bbox
    # Trim horizontally slightly into the solid dirt edges so tiles abut seamlessly
    bw = x1 - x0
    ix = int(round(bw * 0.055))
    cropped = cleaned.crop((x0 + ix, y0, x1 - ix, y1))
    tile = cropped.resize((64, 64), RESAMPLE)
    # Ensure bottom 78% is fully opaque for crisp seam-free stacking above dirt tiles
    arr = np.array(tile, dtype=np.uint8)
    solid_start = 15
    for y in range(solid_start, 64):
        low_a = arr[y, :, 3] < 245
        if np.any(low_a):
            arr[y, low_a, 0] = 68
            arr[y, low_a, 1] = 44
            arr[y, low_a, 2] = 30
            arr[y, low_a, 3] = 255
    tile = Image.fromarray(arr, mode="RGBA")
    return seamless_horizontal_tile(tile, blend_px=5)


def build_platform_tile(cell: Image.Image, out_w: int = 64, out_h: int = 32) -> Image.Image:
    cleaned = remove_white_bg_bfs(cell, min_rgb=214, max_sat=32, bright_cut=240, defringe_passes=2)
    cropped = crop_tight(cleaned)
    # Crop 10% off left/right rounded end-caps so consecutive platform tiles form a continuous bridge
    trim_x = int(round(cropped.width * 0.09))
    if cropped.width - trim_x * 2 > 16:
        cropped = cropped.crop((trim_x, 0, cropped.width - trim_x, cropped.height))
    res = cropped.resize((out_w, out_h), RESAMPLE)
    return seamless_horizontal_tile(res, blend_px=4)


def make_enemy_orb(mana_bolt: Image.Image) -> Image.Image:
    """Create a menacing crimson-violet glowing arcane orb from the mana bolt."""
    arr = np.array(mana_bolt.resize((64, 64), RESAMPLE).convert("RGBA"), dtype=np.float32)
    a = arr[:, :, 3]
    out = np.zeros_like(arr)
    # Build glowing concentric orb
    yy, xx = np.mgrid[0:64, 0:64]
    dist = np.sqrt((xx - 31.5) ** 2 + (yy - 31.5) ** 2)
    core = np.clip(1.0 - dist / 24.0, 0.0, 1.0)
    # Crisp dark rim + magenta-crimson outer + blazing cream center
    out[:, :, 0] = np.clip(255.0 * (core ** 0.55), 0, 255)
    out[:, :, 1] = np.clip(255.0 * (core ** 1.8) * 0.85, 0, 255)
    out[:, :, 2] = np.clip(255.0 * (0.45 + 0.55 * (core ** 1.2)), 0, 255)
    safe_falloff = np.maximum(0.0, 1.0 - dist / 23.0)
    orb_a = np.where(dist < 22.0, np.clip(255.0 * (safe_falloff ** 0.45), 0, 255), 0.0)
    # Dark outer outline ring
    rim = (dist >= 16.5) & (dist <= 20.5)
    out[rim, 0] = 74.0
    out[rim, 1] = 18.0
    out[rim, 2] = 68.0
    orb_a[rim] = 255.0
    out[:, :, 3] = orb_a
    # Mix faint star spark texture inside
    mask = a > 120
    out[mask, 0] = np.clip(out[mask, 0] * 0.82 + 255.0 * 0.18, 0, 255)
    out[mask, 3] = np.maximum(out[mask, 3], (a[mask] * 0.35))
    return Image.fromarray(out.astype(np.uint8), mode="RGBA")


def make_dim_socket(icon: Image.Image) -> Image.Image:
    arr = np.array(icon.convert("RGBA"), dtype=np.float32)
    gray = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    arr[:, :, 0] = gray * 0.28 + 16.0
    arr[:, :, 1] = gray * 0.26 + 18.0
    arr[:, :, 2] = gray * 0.34 + 28.0
    arr[:, :, 3] = arr[:, :, 3] * 0.82
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def make_half_heart(full: Image.Image, empty: Image.Image) -> Image.Image:
    out = empty.copy()
    w, h = full.size
    left_crop = full.crop((0, 0, w // 2, h))
    out.paste(left_crop, (0, 0))
    return out


def make_hero_marker(hero_idle: Image.Image) -> Image.Image:
    sp = crop_tight(hero_idle)
    # Upper-center region focuses cleanly on the knight's helmet & crimson scarf
    cx = int(sp.width * 0.52)
    top_h = int(sp.height * 0.48)
    half_w = top_h // 2
    x0 = max(0, cx - half_w)
    x1 = min(sp.width, x0 + top_h)
    head = sp.crop((x0, 0, x1, top_h))
    return fit_on_canvas(head, 48, 48, align_bottom=False, margin=2)


def build_contact_sheet() -> None:
    items: list[Tuple[str, Image.Image]] = []
    for folder in (TILES_DIR, ACTORS_DIR, WEAPONS_DIR, UI_DIR):
        for p in sorted(folder.glob("*.png")):
            if p.name.startswith(("t_slot", "t_panel", "t_btn")):
                continue
            img = Image.open(p).convert("RGBA")
            # If strip, show frame 0
            if "sheet" in p.name:
                if p.name == "lava_sheet.png":
                    img = img.crop((0, 0, img.width // 2, img.height))
                elif p.name == "torch_wall_sheet.png":
                    img = img.crop((0, 0, img.width // 3, img.height))
                elif p.name == "campfire_sheet.png":
                    img = img.crop((0, 0, img.width // 3, img.height))
                elif p.name == "portal_open_sheet.png":
                    img = img.crop((0, 0, img.width // 4, img.height))
                elif p.name == "hero_sheet.png":
                    img = img.crop((0, 0, img.width // 8, img.height))
                elif p.name in ("skeleton_sheet.png", "boss_demon_sheet.png"):
                    img = img.crop((0, 0, img.width // 4, img.height))
                else:
                    img = img.crop((0, 0, img.width // 3, img.height))
            items.append((p.stem, img))

    cols = 8
    cell_w, cell_h = 128, 128
    rows = max(1, (len(items) + cols - 1) // cols)
    sheet = Image.new("RGBA", (cols * cell_w, rows * cell_h), (26, 22, 43, 255))
    draw = ImageDraw.Draw(sheet)
    for idx, (name, im) in enumerate(items):
        r = idx // cols
        c = idx % cols
        ox = c * cell_w
        oy = r * cell_h
        draw.rectangle((ox + 2, oy + 2, ox + cell_w - 3, oy + cell_h - 3), outline=(52, 48, 78, 255))
        thumb = fit_on_canvas(im, cell_w - 14, cell_h - 30, align_bottom=False, margin=2)
        sheet.alpha_composite(thumb, (ox + 7, oy + 4))
        draw.text((ox + 6, oy + cell_h - 20), name[:17], fill=(235, 228, 198, 255))

    sheet.save(SCRATCH_DIR / "side_art_contact_sheet.png")


def build_scene_preview() -> None:
    w, h = 960, 540
    canvas = Image.open(BG_DIR / "sky_twilight.png").convert("RGBA").resize((w, h), RESAMPLE)
    atmo = Image.open(BG_DIR / "far_mountains.png").convert("RGBA").resize((w, h), RESAMPLE)
    canvas.alpha_composite(atmo)

    tile_px = 36
    ground_y = 404
    grass = Image.open(TILES_DIR / "grass_top.png").convert("RGBA").resize((tile_px, tile_px), RESAMPLE)
    dirt = Image.open(TILES_DIR / "dirt.png").convert("RGBA").resize((tile_px, tile_px), RESAMPLE)

    for tx in range(0, w + tile_px, tile_px):
        canvas.alpha_composite(grass, (tx, ground_y))
        for ty in range(ground_y + tile_px, h, tile_px):
            d_tile = dirt
            depth = (ty - ground_y) // tile_px
            if depth >= 2:
                d_tile = tint_adjust(dirt, brightness=max(0.66, 1.0 - (depth - 1) * 0.12))
            canvas.alpha_composite(d_tile, (tx, ty))

    # Wood bridge platform
    plat = Image.open(TILES_DIR / "platform_wood.png").convert("RGBA").resize((tile_px, 20), RESAMPLE)
    for px in range(540, 540 + tile_px * 5, tile_px):
        canvas.alpha_composite(plat, (px, 272))

    # Grounded trees
    tree = Image.open(TILES_DIR / "tree_prop.png").convert("RGBA")
    tree_h = 160
    tree = tree.resize((int(tree.width * tree_h / tree.height), tree_h), RESAMPLE)
    canvas.alpha_composite(tree, (60, ground_y - tree_h + 6))
    canvas.alpha_composite(tree, (340, ground_y - tree_h + 6))

    # Grounded lantern post (with warm glow)
    torch_strip = Image.open(TILES_DIR / "torch_wall_sheet.png").convert("RGBA")
    torch_f0 = torch_strip.crop((0, 0, torch_strip.width // 3, torch_strip.height))
    th = 76
    torch_f0 = torch_f0.resize((int(torch_f0.width * th / torch_f0.height), th), RESAMPLE)
    canvas = add_radial_glow(canvas, (258, ground_y - 46), 72, (255, 184, 72), 68)
    canvas.alpha_composite(torch_f0, (258 - torch_f0.width // 2, ground_y - th + 4))

    # Chest on platform
    chest = Image.open(TILES_DIR / "chest_closed.png").convert("RGBA")
    ch = 44
    chest = chest.resize((int(chest.width * ch / chest.height), ch), RESAMPLE)
    canvas.alpha_composite(chest, (612, 272 - ch + 4))

    # Campfire
    cf_strip = Image.open(TILES_DIR / "campfire_sheet.png").convert("RGBA")
    cf0 = cf_strip.crop((0, 0, cf_strip.width // 3, cf_strip.height))
    cfh = 52
    cf0 = cf0.resize((int(cf0.width * cfh / cf0.height), cfh), RESAMPLE)
    canvas = add_radial_glow(canvas, (820, ground_y - 22), 86, (255, 146, 54), 84)
    canvas.alpha_composite(cf0, (820 - cf0.width // 2, ground_y - cfh + 6))

    # Hero
    hero_strip = Image.open(ACTORS_DIR / "hero_sheet.png").convert("RGBA")
    h0 = hero_strip.crop((0, 0, hero_strip.width // 8, hero_strip.height))
    hh = 72
    h0 = h0.resize((hh, hh), RESAMPLE)
    canvas.alpha_composite(h0, (170, ground_y - hh + 6))

    # Slime
    sl_strip = Image.open(ACTORS_DIR / "slime_sheet.png").convert("RGBA")
    s0 = sl_strip.crop((0, 0, sl_strip.width // 3, sl_strip.height))
    sh = 44
    s0 = s0.resize((int(s0.width * sh / s0.height), sh), RESAMPLE)
    canvas.alpha_composite(s0, (480, ground_y - sh + 6))

    # Skeleton
    sk_strip = Image.open(ACTORS_DIR / "skeleton_sheet.png").convert("RGBA")
    k0 = sk_strip.crop((0, 0, sk_strip.width // 4, sk_strip.height))
    kh = 68
    k0 = k0.resize((kh, kh), RESAMPLE)
    canvas.alpha_composite(k0, (660, ground_y - kh + 6))

    canvas.save(SCRATCH_DIR / "side_scene_preview.png")


def main() -> None:
    ensure_dirs()
    print("[1/6] Processing parallax backgrounds...")
    make_seamless_panorama(SRC_BG_FOREST, 1280, 720).save(BG_DIR / "sky_twilight.png")
    make_seamless_panorama(SRC_BG_CAVERN, 1280, 720).save(BG_DIR / "sky_underground.png")
    make_seamless_panorama(SRC_BG_MOLTEN, 1280, 720).save(BG_DIR / "sky_molten.png")

    make_atmosphere_layer(1280, 720, "mist_twilight", 101).save(BG_DIR / "far_mountains.png")
    make_atmosphere_layer(1280, 720, "mist_twilight", 202).save(BG_DIR / "mid_ruins.png")
    make_atmosphere_layer(1280, 720, "spores_cavern", 303).save(BG_DIR / "far_caverns.png")
    make_atmosphere_layer(1280, 720, "embers_molten", 404).save(BG_DIR / "mid_pillars.png")

    print("[2/6] Slicing tiles & world props...")
    tp = Image.open(SRC_TILES_PROPS).convert("RGBA")

    grass_cell = split_grid_cell(tp, 4, 4, 0, 0)
    dirt_cell = split_grid_cell(tp, 4, 4, 1, 0)
    mine_cell = split_grid_cell(tp, 4, 4, 2, 0)
    crystal_cell = split_grid_cell(tp, 4, 4, 3, 0)
    brick_cell = split_grid_cell(tp, 4, 4, 0, 1)
    molten_cell = split_grid_cell(tp, 4, 4, 1, 1)
    plat_wood_cell = split_grid_cell(tp, 4, 4, 2, 1)
    plat_stone_cell = split_grid_cell(tp, 4, 4, 3, 1)

    build_grass_top_tile(grass_cell).save(TILES_DIR / "grass_top.png")
    extract_solid_block(dirt_cell, 64, inset_x=0.06, inset_top=0.24, inset_bottom=0.08, seamless_y=True).save(TILES_DIR / "dirt.png")
    draw_grass_tuft(0).save(TILES_DIR / "grass_decor_0.png")
    draw_grass_tuft(1).save(TILES_DIR / "grass_decor_1.png")

    mine_top = extract_solid_block(mine_cell, 64, seamless_y=True)
    mine_top.save(TILES_DIR / "mine_top.png")
    tint_adjust(mine_top, brightness=0.76, saturation=0.88).save(TILES_DIR / "mine_body.png")

    crystal_raw_block = extract_solid_block(crystal_cell, 64, seamless_y=True)
    crystal_top = add_top_rim_glow(crystal_raw_block, (112, 232, 255), 8, 0.38)
    crystal_top.save(TILES_DIR / "crystal_top.png")
    tint_adjust(crystal_raw_block, brightness=0.72, saturation=0.92).save(TILES_DIR / "crystal_body.png")

    brick_raw = extract_solid_block(brick_cell, 64, seamless_y=True)
    add_top_rim_glow(brick_raw, (164, 180, 212), 7, 0.32).save(TILES_DIR / "brick_top.png")
    tint_adjust(brick_raw, brightness=0.74).save(TILES_DIR / "brick_body.png")

    molten_raw = extract_solid_block(molten_cell, 64, seamless_y=True)
    add_top_rim_glow(molten_raw, (255, 168, 62), 9, 0.45).save(TILES_DIR / "molten_top.png")
    tint_adjust(molten_raw, brightness=0.72, saturation=0.95).save(TILES_DIR / "molten_body.png")
    build_lava_strip(molten_raw).save(TILES_DIR / "lava_sheet.png")

    build_platform_tile(plat_wood_cell, 64, 32).save(TILES_DIR / "platform_wood.png")
    build_platform_tile(plat_stone_cell, 64, 32).save(TILES_DIR / "platform_stone.png")
    draw_spikes_tile().save(TILES_DIR / "spikes.png")

    tree_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 0, 2), clear_enclosed_pure_white=True, enclosed_thresh=245)
    fit_on_canvas(tree_raw, 160, 192, align_bottom=True, bottom_pad=2, margin=4).save(TILES_DIR / "tree_prop.png")

    crystal_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 1, 2))
    fit_on_canvas(crystal_raw, 80, 88, align_bottom=True, bottom_pad=2, margin=4).save(TILES_DIR / "crystal_prop.png")

    pillar_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 2, 2))
    fit_on_canvas(pillar_raw, 80, 160, align_bottom=True, bottom_pad=2, margin=4).save(TILES_DIR / "pillar_prop.png")

    lantern_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 3, 2), clear_enclosed_pure_white=True, enclosed_thresh=246)
    l_frames = []
    for i, (br, ga) in enumerate([(1.0, 26), (1.12, 46), (0.94, 18)]):
        fr = make_transform_frame(lantern_raw, 64, 96, align_bottom=True, bottom_pad=2, margin=2, brightness=br)
        fr = add_radial_glow(fr, (42, 36), 18, (255, 178, 62), ga)
        l_frames.append(fr)
    pack_strip(l_frames).save(TILES_DIR / "torch_wall_sheet.png")

    chest_closed_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 0, 3))
    fit_on_canvas(chest_closed_raw, 64, 56, align_bottom=True, bottom_pad=2, margin=2).save(TILES_DIR / "chest_closed.png")

    chest_open_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 1, 3))
    fit_on_canvas(chest_open_raw, 64, 56, align_bottom=True, bottom_pad=2, margin=2).save(TILES_DIR / "chest_open.png")

    cf_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 2, 3))
    cf_frames = []
    for i, (sx, sy, br, ga) in enumerate([(1.0, 1.0, 1.0, 34), (0.97, 1.05, 1.14, 52), (1.03, 0.96, 0.95, 28)]):
        fr = make_transform_frame(cf_raw, 80, 64, sx=sx, sy=sy, align_bottom=True, bottom_pad=2, margin=4, brightness=br)
        fr = add_radial_glow(fr, (40, 32), 26, (255, 148, 48), ga)
        cf_frames.append(fr)
    pack_strip(cf_frames).save(TILES_DIR / "campfire_sheet.png")

    portal_raw = remove_white_bg_bfs(split_grid_cell(tp, 4, 4, 3, 3))
    portal_locked = tint_adjust(portal_raw, brightness=0.58, saturation=0.22, tint=(0.82, 0.86, 1.0))
    fit_on_canvas(portal_locked, 112, 128, align_bottom=True, bottom_pad=2, margin=4).save(TILES_DIR / "portal_locked.png")
    p_frames = []
    for i, (br, sat, ga) in enumerate([(1.0, 1.05, 36), (1.14, 1.22, 62), (1.06, 1.15, 48), (0.96, 1.0, 28)]):
        fr = make_transform_frame(portal_raw, 112, 128, align_bottom=True, bottom_pad=2, margin=4, brightness=br, tint=(0.94, 1.0, 1.06) if i == 1 else None)
        fr = add_radial_glow(fr, (56, 66), 44, (64, 232, 255), ga)
        p_frames.append(fr)
    pack_strip(p_frames).save(TILES_DIR / "portal_open_sheet.png")

    print("[3/6] Slicing hero & enemies...")
    ac = Image.open(SRC_ACTORS).convert("RGBA")
    hero_idle = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 0, 0), clear_enclosed_pure_white=True, enclosed_thresh=246)
    hero_run = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 1, 0), clear_enclosed_pure_white=True, enclosed_thresh=246)
    slime_raw = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 2, 0))
    bat_raw = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 0, 1))
    skel_raw = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 1, 1), clear_enclosed_pure_white=True, enclosed_thresh=245)
    cult_raw = remove_white_bg_bfs(split_grid_cell(ac, 3, 2, 2, 1))

    hero_frames = [
        make_transform_frame(hero_idle, 96, 96, sx=1.0, sy=1.0, dy=0),
        make_transform_frame(hero_idle, 96, 96, sx=1.03, sy=0.96, dy=0),
        make_transform_frame(hero_run, 96, 96, sx=1.02, sy=0.98, angle=-3.0, dy=0),
        make_transform_frame(hero_idle, 96, 96, sx=0.98, sy=1.02, angle=-4.0, dy=-3),
        make_transform_frame(hero_run, 96, 96, sx=1.04, sy=0.96, angle=-5.0, dy=-1),
        make_transform_frame(hero_run, 96, 96, sx=0.98, sy=1.02, angle=-2.0, dy=-4),
        make_transform_frame(hero_run, 96, 96, sx=0.94, sy=1.06, angle=-8.0, dy=-6),  # jump
        add_radial_glow(
            make_transform_frame(hero_idle, 96, 96, sx=1.02, sy=0.98, brightness=1.08, tint=(0.86, 1.0, 1.12)),
            (54, 48),
            34,
            (92, 232, 255),
            54,
        ),  # parry/guard
    ]
    pack_strip(hero_frames).save(ACTORS_DIR / "hero_sheet.png")

    pack_strip([
        make_transform_frame(slime_raw, 80, 64, sx=1.0, sy=1.0),
        make_transform_frame(slime_raw, 80, 64, sx=1.12, sy=0.84),
        make_transform_frame(slime_raw, 80, 64, sx=0.88, sy=1.12, dy=-4),
    ]).save(ACTORS_DIR / "slime_sheet.png")

    pack_strip([
        make_transform_frame(bat_raw, 88, 72, sx=1.0, sy=1.04, align_bottom=False, dy=-3),
        make_transform_frame(bat_raw, 88, 72, sx=1.05, sy=0.88, align_bottom=False, dy=1),
        make_transform_frame(bat_raw, 88, 72, sx=0.96, sy=0.96, angle=5.0, align_bottom=False, dy=3),
    ]).save(ACTORS_DIR / "bat_sheet.png")

    pack_strip([
        make_transform_frame(skel_raw, 96, 96, sx=1.0, sy=1.0, angle=0.0),
        make_transform_frame(skel_raw, 96, 96, sx=1.02, sy=0.97, angle=-3.0, dy=0),
        make_transform_frame(skel_raw, 96, 96, sx=0.98, sy=1.02, angle=2.0, dy=-2),
        make_transform_frame(skel_raw, 96, 96, sx=1.03, sy=0.97, angle=-4.0, dy=-1),
    ]).save(ACTORS_DIR / "skeleton_sheet.png")

    pack_strip([
        add_radial_glow(make_transform_frame(cult_raw, 96, 96, align_bottom=False, dy=0), (48, 48), 32, (62, 212, 255), 32),
        add_radial_glow(make_transform_frame(cult_raw, 96, 96, align_bottom=False, dy=-4, brightness=1.08), (48, 44), 38, (124, 232, 255), 48),
        add_radial_glow(make_transform_frame(cult_raw, 96, 96, align_bottom=False, dy=3, brightness=0.96), (48, 51), 28, (224, 72, 112), 28),
    ]).save(ACTORS_DIR / "cultist_sheet.png")

    print("[4/6] Slicing bosses, weapons & projectiles...")
    bw = Image.open(SRC_BOSSES_WEAPONS).convert("RGBA")
    brute_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 0, 0), clear_enclosed_pure_white=True, enclosed_thresh=246)
    bslime_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 1, 0))
    bdemon_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 2, 0), clear_enclosed_pure_white=True, enclosed_thresh=246)

    pack_strip([
        make_transform_frame(brute_raw, 112, 112, sx=1.0, sy=1.0),
        make_transform_frame(brute_raw, 112, 112, sx=1.05, sy=0.95, angle=-2.0),
        make_transform_frame(brute_raw, 112, 112, sx=0.97, sy=1.03, angle=2.0, dy=-2),
    ]).save(ACTORS_DIR / "brute_sheet.png")

    pack_strip([
        make_transform_frame(bslime_raw, 144, 128, sx=1.0, sy=1.0),
        make_transform_frame(bslime_raw, 144, 128, sx=1.10, sy=0.88),
        make_transform_frame(bslime_raw, 144, 128, sx=0.92, sy=1.08, dy=-5),
    ]).save(ACTORS_DIR / "boss_slime_sheet.png")

    pack_strip([
        add_radial_glow(make_transform_frame(bdemon_raw, 160, 160, align_bottom=False, dy=0), (80, 80), 60, (255, 112, 42), 36),
        add_radial_glow(make_transform_frame(bdemon_raw, 160, 160, sx=1.03, sy=0.98, align_bottom=False, dy=-4, brightness=1.1), (80, 76), 68, (255, 164, 62), 54),
        add_radial_glow(make_transform_frame(bdemon_raw, 160, 160, sx=0.98, sy=1.03, align_bottom=False, dy=2), (80, 82), 56, (224, 68, 38), 32),
        add_radial_glow(make_transform_frame(bdemon_raw, 160, 160, sx=1.04, sy=0.97, align_bottom=False, dy=-2, brightness=1.08), (80, 78), 64, (255, 142, 48), 46),
    ]).save(ACTORS_DIR / "boss_demon_sheet.png")

    sword_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 0, 1), clear_enclosed_pure_white=True, enclosed_thresh=246)
    staff_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 1, 1))
    bow_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 2, 1), clear_enclosed_pure_white=True, enclosed_thresh=245)

    fit_on_canvas(sword_raw, 96, 96, align_bottom=False, margin=4).save(WEAPONS_DIR / "weapon_sword.png")
    fit_on_canvas(staff_raw, 96, 96, align_bottom=False, margin=4).save(WEAPONS_DIR / "weapon_staff.png")
    fit_on_canvas(bow_raw, 96, 96, align_bottom=False, margin=4).save(WEAPONS_DIR / "weapon_bow.png")

    beam_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 0, 2), min_rgb=228, max_sat=24, bright_cut=245, defringe_passes=1)
    bolt_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 1, 2), min_rgb=228, max_sat=24, bright_cut=245, defringe_passes=1)
    arrow_raw = remove_white_bg_bfs(split_grid_cell(bw, 3, 3, 2, 2), min_rgb=222, max_sat=28, bright_cut=243, defringe_passes=1)

    fit_on_canvas(beam_raw, 64, 64, align_bottom=False, margin=2).save(WEAPONS_DIR / "proj_sword_beam.png")
    bolt_img = fit_on_canvas(bolt_raw, 64, 64, align_bottom=False, margin=2)
    bolt_img.save(WEAPONS_DIR / "proj_mana_bolt.png")
    fit_on_canvas(arrow_raw, 64, 64, align_bottom=False, margin=2).save(WEAPONS_DIR / "proj_fire_arrow.png")
    make_enemy_orb(bolt_img).save(WEAPONS_DIR / "proj_enemy_orb.png")

    print("[5/6] Slicing UI icons...")
    ui = Image.open(SRC_UI_ICONS).convert("RGBA")
    heart_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 0, 0))
    mana_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 1, 0), min_rgb=224, max_sat=28, bright_cut=243, defringe_passes=2)
    coin_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 2, 0))
    potion_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 0, 1))
    ward_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 1, 1))
    skull_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 2, 1))
    dash_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 0, 2))
    whirl_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 1, 2), clear_enclosed_pure_white=True, enclosed_thresh=245)
    parry_raw = remove_white_bg_bfs(split_grid_cell(ui, 3, 3, 2, 2), clear_enclosed_pure_white=True, enclosed_thresh=246)

    heart_full = fit_on_canvas(heart_raw, 64, 64, align_bottom=False, margin=2)
    heart_empty = make_dim_socket(heart_full)
    heart_full.save(UI_DIR / "t_heart_full.png")
    heart_empty.save(UI_DIR / "t_heart_empty.png")
    make_half_heart(heart_full, heart_empty).save(UI_DIR / "t_heart_half.png")

    mana_full = fit_on_canvas(mana_raw, 64, 64, align_bottom=False, margin=2)
    mana_full.save(UI_DIR / "t_mana_full.png")
    make_dim_socket(mana_full).save(UI_DIR / "t_mana_empty.png")

    fit_on_canvas(coin_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "t_coin.png")
    fit_on_canvas(potion_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_potion.png")
    fit_on_canvas(ward_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_ward.png")
    fit_on_canvas(skull_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "t_boss_skull.png")
    fit_on_canvas(dash_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_dash.png")
    fit_on_canvas(whirl_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_whirl.png")
    fit_on_canvas(parry_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_parry.png")

    # Weapon & beam icons directly from crisp AI weapon renders
    fit_on_canvas(sword_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_sword.png")
    fit_on_canvas(staff_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_staff.png")
    fit_on_canvas(bow_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_bow.png")
    fit_on_canvas(beam_raw, 64, 64, align_bottom=False, margin=2).save(UI_DIR / "ic_beam.png")
    make_hero_marker(hero_idle).save(UI_DIR / "t_hero_marker.png")

    print("[6/6] Rendering QA previews...")
    build_contact_sheet()
    build_scene_preview()
    print("DONE! Preview saved to:", SCRATCH_DIR / "side_art_contact_sheet.png")
    print("DONE! Scene preview saved to:", SCRATCH_DIR / "side_scene_preview.png")


if __name__ == "__main__":
    main()

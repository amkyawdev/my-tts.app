#!/usr/bin/env python3
"""Render the app icon and every platform size from one 1024px master.

Pure stdlib: no Pillow, no ImageMagick. Shapes are rasterised with 3x
supersampling so the rounded corners and bars stay clean at 48px.
"""
import json
import math
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024
SS = 3  # supersampling factor

TOP = (79, 70, 229)      # #4F46E5
BOTTOM = (14, 159, 143)  # #0E9F8F


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def rounded_rect(x, y, x0, y0, x1, y1, r):
    if x < x0 or x > x1 or y < y0 or y > y1:
        return False
    cx = min(max(x, x0 + r), x1 - r)
    cy = min(max(y, y0 + r), y1 - r)
    return (x - cx) ** 2 + (y - cy) ** 2 <= r * r


def render_master(size=S, radius_ratio=0.225, padding_ratio=0.0):
    """Rounded-square tile with a waveform. Returns raw RGBA bytes."""
    pad = size * padding_ratio
    box = (pad, pad, size - pad, size - pad)
    radius = (box[2] - box[0]) * radius_ratio

    # waveform bars: (centre offset, height) in units of the tile width
    bars = [(-0.30, 0.26), (-0.18, 0.44), (-0.06, 0.60), (0.06, 0.42), (0.18, 0.30)]
    bar_w = 0.085

    buf = bytearray(size * size * 4)
    inv = 1.0 / (SS * SS)
    for y in range(size):
        for x in range(size):
            r = g = b = a = 0
            for sy in range(SS):
                for sx in range(SS):
                    px = x + (sx + 0.5) / SS
                    py = y + (sy + 0.5) / SS
                    if not rounded_rect(px, py, box[0], box[1], box[2], box[3], radius):
                        continue
                    t = (px - box[0] + py - box[1]) / (2.0 * (box[2] - box[0]))
                    col = lerp(TOP, BOTTOM, min(1.0, max(0.0, t)))

                    cx, cy = size / 2, size / 2
                    inside = False
                    for off, height in bars:
                        bx = cx + off * size
                        bw = bar_w * size / 2
                        bh = height * size / 2
                        if abs(px - bx) <= bw and abs(py - cy) <= bh:
                            inside = True
                            break
                    if inside:
                        col = (255, 255, 255)

                    r += col[0]
                    g += col[1]
                    b += col[2]
                    a += 255
            i = (y * size + x) * 4
            buf[i] = int(r * inv)
            buf[i + 1] = int(g * inv)
            buf[i + 2] = int(b * inv)
            buf[i + 3] = int(a * inv)
    return bytes(buf), size


def resize(rgba, src, dst):
    """Box filter downscale; only used for square power-of-two-ish sizes."""
    out = bytearray(dst * dst * 4)
    scale = src / dst
    for y in range(dst):
        y0 = int(y * scale)
        y1 = max(y0 + 1, int((y + 1) * scale))
        for x in range(dst):
            x0 = int(x * scale)
            x1 = max(x0 + 1, int((x + 1) * scale))
            r = g = b = a = n = 0
            for yy in range(y0, min(y1, src)):
                row = yy * src * 4
                for xx in range(x0, min(x1, src)):
                    i = row + xx * 4
                    r += rgba[i]
                    g += rgba[i + 1]
                    b += rgba[i + 2]
                    a += rgba[i + 3]
                    n += 1
            j = (y * dst + x) * 4
            out[j] = r // n
            out[j + 1] = g // n
            out[j + 2] = b // n
            out[j + 3] = a // n
    return bytes(out)


def write_png(path, rgba, size):
    raw = b''.join(b'\x00' + rgba[y * size * 4:(y + 1) * size * 4] for y in range(size))

    def chunk(tag, data):
        return (struct.pack('>I', len(data)) + tag + data +
                struct.pack('>I', zlib.crc32(tag + data) & 0xFFFFFFFF))

    png = (b'\x89PNG\r\n\x1a\n' +
           chunk(b'IHDR', struct.pack('>IIBBBBB', size, size, 8, 6, 0, 0, 0)) +
           chunk(b'IDAT', zlib.compress(raw, 9)) +
           chunk(b'IEND', b''))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as fh:
        fh.write(png)


def main():
    master, _ = render_master(S)
    out = os.path.join(ROOT, 'icon.png')
    write_png(out, master, S)
    print('wrote', out)

    sizes = {}
    def get(n):
        if n not in sizes:
            sizes[n] = master if n == S else resize(master, S, n)
        return sizes[n]

    # Android launcher icons
    for folder, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        path = os.path.join(ROOT, 'android/app/src/main/res', f'mipmap-{folder}', 'ic_launcher.png')
        write_png(path, get(px), px)

    # iOS app icons
    ios = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')
    mapping = {
        'Icon-App-20x20@1x.png': 20, 'Icon-App-20x20@2x.png': 40, 'Icon-App-20x20@3x.png': 60,
        'Icon-App-29x29@1x.png': 29, 'Icon-App-29x29@2x.png': 58, 'Icon-App-29x29@3x.png': 87,
        'Icon-App-40x40@1x.png': 40, 'Icon-App-40x40@2x.png': 80, 'Icon-App-40x40@3x.png': 120,
        'Icon-App-60x60@2x.png': 120, 'Icon-App-60x60@3x.png': 180,
        'Icon-App-76x76@1x.png': 76, 'Icon-App-76x76@2x.png': 152,
        'Icon-App-83.5x83.5@2x.png': 167, 'Icon-App-1024x1024@1x.png': 1024,
    }
    for name, px in mapping.items():
        write_png(os.path.join(ios, name), get(px), px)

    # Web / PWA
    web = os.path.join(ROOT, 'web')
    write_png(os.path.join(web, 'favicon.png'), get(32), 32)
    write_png(os.path.join(web, 'icons/Icon-192.png'), get(192), 192)
    write_png(os.path.join(web, 'icons/Icon-512.png'), get(512), 512)
    write_png(os.path.join(web, 'icons/Icon-maskable-192.png'), get(192), 192)
    write_png(os.path.join(web, 'icons/Icon-maskable-512.png'), get(512), 512)
    print('icons written')


if __name__ == '__main__':
    main()

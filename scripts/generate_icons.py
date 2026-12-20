"""Draws the Gestão Salão icon (scissors on Material's default purple) and
writes every size each platform needs.

    python3 scripts/generate_icons.py            # from the repository root
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw

BACKGROUND = (0x67, 0x50, 0xA4, 255)
FOREGROUND = (0xEA, 0xDD, 0xFF, 255)
SUPERSAMPLING = 4
ROOT = Path(__file__).resolve().parent.parent


def scissors_mask(size, glyph_fraction):
    """The scissors as an alpha mask, centred, `glyph_fraction` of `size` tall."""
    canvas = size * SUPERSAMPLING
    mask = Image.new('L', (canvas, canvas), 0)
    draw = ImageDraw.Draw(mask)
    unit = canvas * glyph_fraction / 1000
    offset_x = canvas / 2 - 500 * unit
    offset_y = canvas / 2 - 500 * unit

    def point(x, y):
        return (offset_x + x * unit, offset_y + y * unit)

    pivot = (500, 520)
    blade_tips = [(290, 0), (710, 0)]
    ring_centres = [(715, 825), (285, 825)]
    blade_half_width = 95
    arm_width = 110
    ring_outer = 175
    ring_inner = 92
    pivot_hole = 30

    for tip, ring in zip(blade_tips, ring_centres):
        length = math.dist(tip, pivot)
        direction = ((pivot[0] - tip[0]) / length, (pivot[1] - tip[1]) / length)
        normal = (-direction[1], direction[0])
        past_pivot = pivot
        draw.polygon(
            [
                point(*tip),
                point(past_pivot[0] + normal[0] * blade_half_width,
                      past_pivot[1] + normal[1] * blade_half_width),
                point(past_pivot[0] - normal[0] * blade_half_width,
                      past_pivot[1] - normal[1] * blade_half_width),
            ],
            fill=255,
        )
        draw.line([point(*pivot), point(*ring)], fill=255, width=round(arm_width * unit))
        draw.ellipse(
            [point(ring[0] - ring_outer, ring[1] - ring_outer),
             point(ring[0] + ring_outer, ring[1] + ring_outer)],
            fill=255,
        )

    pivot_disc = 100
    draw.ellipse(
        [point(pivot[0] - pivot_disc, pivot[1] - pivot_disc),
         point(pivot[0] + pivot_disc, pivot[1] + pivot_disc)],
        fill=255,
    )

    for ring in ring_centres:
        draw.ellipse(
            [point(ring[0] - ring_inner, ring[1] - ring_inner),
             point(ring[0] + ring_inner, ring[1] + ring_inner)],
            fill=0,
        )

    draw.ellipse(
        [point(pivot[0] - pivot_hole, pivot[1] - pivot_hole),
         point(pivot[0] + pivot_hole, pivot[1] + pivot_hole)],
        fill=0,
    )

    return mask.resize((size, size), Image.LANCZOS)


def shape_mask(size, shape, margin_fraction=0.0):
    canvas = size * SUPERSAMPLING
    mask = Image.new('L', (canvas, canvas), 0)
    draw = ImageDraw.Draw(mask)
    margin = canvas * margin_fraction
    box = [margin, margin, canvas - margin, canvas - margin]

    if shape == 'circle':
        draw.ellipse(box, fill=255)
    elif shape == 'rounded':
        draw.rounded_rectangle(box, radius=(canvas - 2 * margin) * 0.225, fill=255)
    else:
        draw.rectangle(box, fill=255)

    return mask.resize((size, size), Image.LANCZOS)


def icon(size, shape='circle', glyph_fraction=0.58, margin_fraction=0.0):
    image = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    background = Image.new('RGBA', (size, size), BACKGROUND)
    foreground = Image.new('RGBA', (size, size), FOREGROUND)
    image.paste(background, mask=shape_mask(size, shape, margin_fraction))
    image.paste(foreground, mask=scissors_mask(size, glyph_fraction))

    return image


def layer(size, color, glyph_fraction):
    image = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    image.paste(Image.new('RGBA', (size, size), color), mask=scissors_mask(size, glyph_fraction))

    return image


def save(image, relative_path, opaque=False):
    path = ROOT / relative_path
    path.parent.mkdir(parents=True, exist_ok=True)

    if opaque:
        image = image.convert('RGB')

    image.save(path)


ANDROID_DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
ADAPTIVE_GLYPH = 0.5
MASKABLE_GLYPH = 0.62


def write_android(res_folder):
    for density, scale in ANDROID_DENSITIES.items():
        folder = f'{res_folder}/mipmap-{density}'
        adaptive_size = round(108 * scale)
        save(icon(round(48 * scale)), f'{folder}/ic_launcher.png')
        save(Image.new('RGBA', (adaptive_size, adaptive_size), BACKGROUND),
             f'{folder}/ic_launcher_background.png')
        save(layer(adaptive_size, FOREGROUND, ADAPTIVE_GLYPH), f'{folder}/ic_launcher_foreground.png')
        save(layer(adaptive_size, (255, 255, 255, 255), ADAPTIVE_GLYPH),
             f'{folder}/ic_launcher_monochrome.png')

    adaptive_xml = ROOT / res_folder / 'mipmap-anydpi-v26' / 'ic_launcher.xml'
    adaptive_xml.parent.mkdir(parents=True, exist_ok=True)
    adaptive_xml.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '  <background android:drawable="@mipmap/ic_launcher_background"/>\n'
        '  <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '  <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>\n'
        '</adaptive-icon>\n'
    )


def write_web(folder, icons_folder):
    save(icon(192), f'{icons_folder}/Icon-192.png')
    save(icon(512), f'{icons_folder}/Icon-512.png')
    save(icon(192, shape='square', glyph_fraction=MASKABLE_GLYPH), f'{icons_folder}/Icon-maskable-192.png')
    save(icon(512, shape='square', glyph_fraction=MASKABLE_GLYPH), f'{icons_folder}/Icon-maskable-512.png')
    save(icon(180, shape='square'), f'{icons_folder}/apple-touch-icon.png', opaque=True)
    icon(64).save(ROOT / folder / 'favicon.ico', sizes=[(16, 16), (32, 32), (48, 48), (64, 64)])


def write_ios_from_contents(folder):
    contents = json.loads((ROOT / folder / 'Contents.json').read_text())

    for image in contents['images']:
        name = image.get('filename')

        if not name:
            continue

        points = float(image['size'].split('x')[0])
        scale = float(image['scale'].rstrip('x'))
        save(icon(round(points * scale), shape='square'), f'{folder}/{name}', opaque=True)


def write_macos(folder):
    for size in [16, 32, 64, 128, 256, 512, 1024]:
        save(icon(size, shape='rounded', margin_fraction=0.098), f'{folder}/app_icon_{size}.png')


def main():
    save(icon(1024), 'icons/gestao_salao_1024.png')
    write_android('icons/android/res')
    save(icon(512, shape='square'), 'icons/android/play_store_512.png', opaque=True)
    write_ios_from_contents('icons/ios')
    write_web('icons/web', 'icons/web')

    write_android('android/app/src/main/res')
    write_ios_from_contents('ios/Runner/Assets.xcassets/AppIcon.appiconset')
    write_macos('macos/Runner/Assets.xcassets/AppIcon.appiconset')
    write_web('web', 'web/icons')
    save(icon(32), 'web/favicon.png')
    icon(256).save(ROOT / 'windows/runner/resources/app_icon.ico',
                   sizes=[(16, 16), (32, 32), (48, 48), (256, 256)])


if __name__ == '__main__':
    import sys

    if sys.argv[1:] == ['--preview']:
        save(icon(1024), '/tmp/gestao_salao_icon_preview.png')
        save(icon(1024, shape='square', glyph_fraction=MASKABLE_GLYPH),
             '/tmp/gestao_salao_icon_preview_maskable.png')
    else:
        main()

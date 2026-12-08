#!/usr/bin/env python3
import io
from pathlib import Path

from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
WIDTH, HEIGHT = 1200, 630
TARGET_WIDTH = 1000


def display_font(size):
    font = TTFont(ROOT / "fonts" / "display.woff2")
    font.flavor = None
    buffer = io.BytesIO()
    font.save(buffer)
    buffer.seek(0)
    return ImageFont.truetype(buffer, size)


probe = display_font(100)
probe_width = ImageDraw.Draw(Image.new("RGB", (1, 1))).textbbox((0, 0), "Dhoni", font=probe)[2]
font = display_font(round(100 * TARGET_WIDTH / max(probe_width, 1)))

image = Image.new("RGB", (WIDTH, HEIGHT), "#000")
draw = ImageDraw.Draw(image)
bbox = draw.textbbox((0, 0), "Dhoni", font=font)
x = (WIDTH - (bbox[2] - bbox[0])) / 2 - bbox[0]
y = (HEIGHT - (bbox[3] - bbox[1])) / 2 - bbox[1]
draw.text((x, y), "Dhoni", font=font, fill="#fff")
image.save(ROOT / "og.png", optimize=True)
print(ROOT / "og.png")

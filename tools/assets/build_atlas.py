#!/usr/bin/env python3
"""Builds assets/textures/atlas.png (4x4 tiles of 128 px = 512x512, GDD 11.4 max 1024) from CC0 Poly Haven textures.
Tile index = TerrainGen.Block id - 1. Plank, stone brick and glass are the CC0 sources with lines or tint drawn on top."""
import sys
from PIL import Image, ImageDraw, ImageEnhance
SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/gd/b1/textures"
T = 128
def load(n, crop=(0, 0, 512, 512)):
    im = Image.open(f"{SRC}/{n}_diff_1k.jpg").convert("RGB").crop(crop).resize((T, T), Image.LANCZOS)
    return im
def tint(im, rgb, k):
    return Image.blend(im, Image.new("RGB", im.size, rgb), k)
tiles = {}
tiles[0] = tint(load("aerial_grass_rock", (300, 300, 800, 800)), (70, 140, 50), 0.35)   # grass
tiles[1] = load("brown_mud")                                    # dirt
tiles[2] = load("rock_boulder_dry")                             # stone
tiles[3] = tint(load("sand_01"), (235, 215, 160), 0.45)                                      # sand
tiles[4] = load("rocky_terrain")                                # gravel
tiles[5] = load("snow_01")                                      # snow
tiles[6] = tint(load("mud_cracked_dry_03"), (170, 110, 90), 0.3)  # clay
tiles[7] = load("bark_brown_02")                                # log
tiles[8] = tint(load("forest_floor"), (40, 130, 40), 0.5)       # leaves
pl = tint(load("bark_brown_02"), (190, 140, 80), 0.5)
d = ImageDraw.Draw(pl)
for y in range(0, T, 32):
    d.line([(0, y), (T, y)], fill=(70, 45, 20), width=3)
tiles[9] = pl                                                   # plank
sb = ImageEnhance.Brightness(load("rock_boulder_dry")).enhance(0.9)
d = ImageDraw.Draw(sb)
for r, y in enumerate(range(0, T, 32)):
    d.line([(0, y), (T, y)], fill=(40, 40, 42), width=3)
    off = 0 if r % 2 == 0 else 32
    for x in range(off, T, 64):
        d.line([(x, y), (x, y + 32)], fill=(40, 40, 42), width=3)
tiles[10] = sb                                                  # stone brick
gl = Image.new("RGB", (T, T), (190, 225, 235))
d = ImageDraw.Draw(gl)
d.rectangle([2, 2, T - 3, T - 3], outline=(120, 170, 190), width=4)
d.line([(20, 100), (60, 40)], fill=(240, 250, 255), width=5)
tiles[11] = gl                                                  # glass (opaque in M4)
tiles[12] = tint(load("aerial_beach_01"), (215, 190, 130), 0.35)  # sandstone
atlas = Image.new("RGB", (T * 4, T * 4), (255, 0, 255))
for i, im in tiles.items():
    atlas.paste(im, ((i % 4) * T, (i // 4) * T))
atlas.save("assets/textures/atlas.png", optimize=True)
print("atlas", atlas.size)

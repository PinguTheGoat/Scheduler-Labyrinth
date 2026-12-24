from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(r"c:\Users\l3br0\Desktop\leb folder\college\2nd year\2nd sem\Operating Systems\Finals\scheduler's-labyrinth")
PROP_DIR = ROOT / "systems" / "world" / "sprites"
MENU_DIR = ROOT / "ui" / "menu" / "sprites"
PROP_DIR.mkdir(parents=True, exist_ok=True)
MENU_DIR.mkdir(parents=True, exist_ok=True)


def px(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def add_outline(img: Image.Image, outline=(14, 16, 26, 255)) -> Image.Image:
    out = img.copy()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if img.getpixel((x, y))[3] > 0:
                continue
            for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and img.getpixel((nx, ny))[3] > 0:
                    out.putpixel((x, y), outline)
                    break
    return out


def make_data_shard() -> None:
    img = Image.new("RGBA", (16, 22), (0, 0, 0, 0))
    # Faceted crystal body
    rows = [
        (3, 7, 8), (4, 6, 9), (5, 5, 10), (6, 4, 11), (7, 4, 11),
        (8, 3, 12), (9, 3, 12), (10, 3, 12), (11, 3, 12), (12, 4, 11),
        (13, 4, 11), (14, 5, 10), (15, 6, 9), (16, 7, 8), (17, 7, 8)
    ]
    for y, x0, x1 in rows:
        for x in range(x0, x1 + 1):
            if x <= 6:
                col = (130, 245, 255, 255)
            elif x <= 9:
                col = (56, 200, 232, 255)
            else:
                col = (28, 130, 178, 255)
            if y <= 6 and x in (6, 7):
                col = (225, 255, 255, 255)
            px(img, x, y, col)
    px(img, 6, 8, (235, 255, 255, 255))
    px(img, 6, 9, (200, 250, 255, 255))
    add_outline(img, (12, 22, 38, 255)).save(PROP_DIR / "data_shard.png")


def make_kernel_shrine() -> None:
    img = Image.new("RGBA", (32, 44), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Stepped pedestal
    draw.rectangle([4, 38, 27, 42], fill=(56, 66, 84, 255))
    draw.rectangle([5, 38, 26, 39], fill=(92, 108, 130, 255))
    draw.rectangle([7, 34, 24, 37], fill=(66, 78, 98, 255))
    draw.rectangle([8, 34, 23, 35], fill=(104, 120, 144, 255))
    # Obelisk shaft
    for y in range(10, 34):
        inset = 10 + (1 if y < 14 else 0) + (1 if y < 12 else 0)
        for x in range(inset, 32 - inset):
            col = (84, 98, 120, 255) if x < 16 else (58, 68, 86, 255)
            if x == inset:
                col = (118, 136, 160, 255)
            px(img, x, y, col)
    # Tip
    draw.rectangle([14, 7, 17, 9], fill=(98, 114, 138, 255))
    px(img, 15, 6, (128, 146, 170, 255))
    px(img, 16, 6, (128, 146, 170, 255))
    # Moss patches
    for mx, my in [(8, 34), (9, 34), (10, 35), (11, 28), (12, 29), (19, 22), (20, 22)]:
        px(img, mx, my, (74, 168, 92, 255))
    # Glowing emerald CPU rune core
    draw.rectangle([13, 17, 18, 23], fill=(42, 170, 108, 255))
    draw.rectangle([14, 18, 17, 22], fill=(96, 242, 152, 255))
    draw.rectangle([15, 19, 16, 21], fill=(215, 255, 228, 255))
    add_outline(img, (12, 14, 24, 255)).save(PROP_DIR / "kernel_shrine.png")


def make_runic_signpost() -> None:
    img = Image.new("RGBA", (26, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Stone base
    draw.rectangle([5, 27, 20, 30], fill=(54, 62, 78, 255))
    # Tablet body
    draw.rectangle([6, 8, 19, 26], fill=(74, 86, 106, 255))
    draw.rectangle([8, 6, 17, 7], fill=(98, 112, 134, 255))
    draw.rectangle([6, 8, 7, 26], fill=(104, 118, 140, 255))
    draw.rectangle([18, 8, 19, 26], fill=(50, 58, 74, 255))
    # Moss
    for mx, my in [(7, 7), (8, 7), (16, 8), (17, 9), (6, 24), (7, 25)]:
        px(img, mx, my, (78, 172, 94, 255))
    # Golden & cyan etched runes
    draw.rectangle([9, 11, 16, 12], fill=(242, 193, 78, 255))
    draw.rectangle([9, 15, 14, 16], fill=(82, 199, 217, 255))
    draw.rectangle([9, 19, 16, 20], fill=(242, 193, 78, 255))
    px(img, 16, 15, (242, 193, 78, 255))
    add_outline(img, (12, 14, 22, 255)).save(PROP_DIR / "runic_signpost.png")


def make_egg(filename: str, base: tuple, hi: tuple, shadow: tuple, spot: tuple, rune: tuple) -> None:
    img = Image.new("RGBA", (22, 26), (0, 0, 0, 0))
    # Oval egg profile
    spans = {
        4: (9, 12), 5: (7, 14), 6: (6, 15), 7: (5, 16), 8: (5, 16),
        9: (4, 17), 10: (4, 17), 11: (4, 17), 12: (3, 18), 13: (3, 18),
        14: (3, 18), 15: (3, 18), 16: (4, 17), 17: (4, 17), 18: (5, 16),
        19: (5, 16), 20: (6, 15), 21: (7, 14), 22: (9, 12)
    }
    for y, (x0, x1) in spans.items():
        for x in range(x0, x1 + 1):
            if x <= x0 + 2 and y <= 14:
                col = hi
            elif x >= x1 - 2 or y >= 20:
                col = shadow
            else:
                col = base
            px(img, x, y, col + (255,))
    # Specular pixel highlight
    for hx, hy in [(7, 7), (8, 7), (7, 8), (6, 9)]:
        px(img, hx, hy, (255, 255, 245, 255))
    # Arcane spots & central rune
    for sx, sy in [(13, 8), (14, 9), (6, 16), (7, 17), (14, 17), (15, 18)]:
        px(img, sx, sy, spot + (255,))
    for rx, ry in [(10, 12), (11, 12), (10, 13), (11, 13), (9, 13), (12, 13), (10, 11), (11, 14)]:
        px(img, rx, ry, rune + (255,))
    add_outline(img, (12, 14, 22, 255)).save(PROP_DIR / filename)


def make_labyrinth_crest() -> None:
    img = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Golden diamond shield frame
    pts = [(24, 3), (43, 22), (24, 44), (5, 22)]
    draw.polygon(pts, fill=(24, 30, 48, 255))
    draw.line(pts + [pts[0]], fill=(217, 164, 65, 255), width=2)
    # Inner CPU chip square
    draw.rectangle([16, 15, 32, 31], fill=(38, 54, 82, 255), outline=(82, 199, 217, 255))
    # CPU pins
    for offset in [18, 22, 26, 30]:
        draw.rectangle([offset, 11, offset + 1, 14], fill=(242, 193, 78, 255))
        draw.rectangle([offset, 32, offset + 1, 35], fill=(242, 193, 78, 255))
        draw.rectangle([12, offset - 1, 15, offset], fill=(242, 193, 78, 255))
        draw.rectangle([33, offset - 1, 36, offset], fill=(242, 193, 78, 255))
    # Glowing core blade
    draw.rectangle([22, 18, 26, 28], fill=(242, 193, 78, 255))
    draw.rectangle([23, 19, 25, 27], fill=(255, 245, 196, 255))
    add_outline(img, (10, 12, 20, 255)).save(MENU_DIR / "labyrinth_crest.png")


make_data_shard()
make_kernel_shrine()
make_runic_signpost()
make_egg("egg_01_obsidian.png", (48, 54, 76), (78, 88, 118), (28, 32, 46), (88, 224, 174), (160, 255, 218))
make_egg("egg_02_amber.png", (214, 134, 42), (245, 182, 82), (146, 78, 22), (255, 232, 132), (255, 248, 205))
make_egg("egg_03_emerald.png", (52, 174, 96), (98, 224, 136), (30, 112, 62), (192, 255, 165), (235, 255, 215))
make_egg("egg_04_amethyst.png", (134, 68, 204), (182, 112, 242), (82, 36, 132), (242, 174, 255), (255, 228, 255))
make_egg("egg_05_astral.png", (48, 164, 214), (104, 218, 248), (28, 102, 148), (208, 248, 255), (255, 255, 255))
make_egg("egg_06_volcanic.png", (206, 66, 52), (244, 118, 72), (132, 32, 28), (250, 208, 82), (255, 242, 168))
make_labyrinth_crest()
print("Generated all crisp pixel-art props and crest.")

# 《咸鱼飞升》远景贴图生成器（掘地求生式手绘拼贴感）
# 用法: python3 art/generate_far_textures.py   输出 ../assets/far_*.png / sand_tile.png
# 全部横向无缝平铺；近景真3D精灵见 ../blender/generate_sprites.py
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
os.makedirs(OUT, exist_ok=True)
rng = random.Random(20261229)

def wrap_noise(w, h, cells_x, cells_y, seed):
    """横向环绕的值噪声（可无缝平铺）。"""
    r = np.random.default_rng(seed)
    grid = r.random((cells_y + 1, cells_x))
    xs = np.linspace(0, cells_x, w, endpoint=False)
    ys = np.linspace(0, cells_y, h, endpoint=False)
    x0 = np.floor(xs).astype(int) % cells_x; x1 = (x0 + 1) % cells_x
    y0 = np.floor(ys).astype(int); y1 = np.minimum(y0 + 1, cells_y)
    fx = xs - np.floor(xs); fy = ys - np.floor(ys)
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy)
    top = grid[np.ix_(y0, x0)] * (1 - fx) + grid[np.ix_(y0, x1)] * fx
    bot = grid[np.ix_(y1, x0)] * (1 - fx) + grid[np.ix_(y1, x1)] * fx
    return top * (1 - fy[:, None]) + bot * fy[:, None]

def fbm(w, h, seed, octaves=5, base_x=4, base_y=2):
    total, amp, norm = np.zeros((h, w)), 1.0, 0.0
    for i in range(octaves):
        total += amp * wrap_noise(w, h, base_x << i, max(1, base_y << i), seed + i * 17)
        norm += amp; amp *= 0.55
    return total / norm

def brush_strokes(img, count, colors, y_range, len_range=(30, 130), wid_range=(3, 9), alpha=(14, 42)):
    """短笔触：手绘质感。横向环绕绘制保证无缝。"""
    w, h = img.size
    ov = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    for _ in range(count):
        x = rng.uniform(0, w); y = rng.uniform(*y_range)
        ln = rng.uniform(*len_range); ang = rng.uniform(-0.16, 0.16)
        c = rng.choice(colors); a = rng.randint(*alpha); wd = rng.uniform(*wid_range)
        dx, dy = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2
        for ox in (-w, 0, w):
            d.line([x - dx + ox, y - dy, x + dx + ox, y + dy], fill=(*c, a), width=max(1, int(wd)))
    img.alpha_composite(ov.filter(ImageFilter.GaussianBlur(1.2)))

def save(img, name):
    img.save(os.path.join(OUT, name)); print("WROTE", name, img.size)

W, H = 1024, 512

# ---------- 远景海底剪影：岩柱 + 海草丛 + 沉船影，透明底 ----------
img = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
ridge = fbm(W, 1, 11, 4, 6, 1)[0]
for layer, (col, base, amp, alpha) in enumerate([
        ((10, 52, 74), 300, 150, 150), ((7, 38, 58), 380, 130, 200), ((4, 26, 42), 450, 95, 235)]):
    pts = []
    for x in range(0, W + 1, 8):
        y = base - ridge[x % W] * amp - 26 * math.sin(x / W * math.pi * 2 * (layer + 2) + layer)
        pts.append((x, y))
    d.polygon(pts + [(W, H), (0, H)], fill=(*col, alpha))
for _ in range(46):  # 海草剪影
    x = rng.uniform(0, W); hgt = rng.uniform(70, 210); sway = rng.uniform(-26, 26)
    col = rng.choice([(6, 44, 52, 190), (8, 58, 58, 170), (5, 34, 48, 210)])
    for ox in (-W, 0, W):
        pts = [(x + ox + sway * (t ** 1.6) + 7 * math.sin(t * 9 + x), H - t * hgt) for t in np.linspace(0, 1, 14)]
        d.line(pts, fill=col, width=rng.randint(4, 8))
for _ in range(26):  # 小鱼群剪影
    x = rng.uniform(0, W); y = rng.uniform(40, 240); s = rng.uniform(6, 15)
    for ox in (-W, 0, W):
        d.polygon([(x+ox, y), (x+ox+s*1.7, y-s*0.45), (x+ox+s*1.7, y+s*0.45)], fill=(9, 48, 70, 120))
        d.ellipse([x+ox-s, y-s*0.4, x+ox+s*0.4, y+s*0.4], fill=(9, 48, 70, 120))
brush_strokes(img, 500, [(20, 90, 110), (12, 64, 88), (30, 120, 130)], (120, H), alpha=(8, 26))
save(img, "far_sea.png")

# ---------- 丁达尔光束（海面下，透明） ----------
img = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
for _ in range(9):
    x = rng.uniform(0, W); wd = rng.uniform(26, 90); tilt = rng.uniform(60, 150)
    for ox in (-W, 0, W):
        d.polygon([(x+ox, 0), (x+ox+wd, 0), (x+ox+wd+tilt, H), (x+ox+tilt, H)],
                  fill=(170, 235, 245, rng.randint(16, 34)))
save(img.filter(ImageFilter.GaussianBlur(14)), "far_rays.png")

# ---------- 远景云海：手绘云团带，透明底 ----------
img = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
for layer, (col, ybase, alpha, rmin, rmax) in enumerate([
        ((214, 230, 242), 330, 120, 60, 130), ((238, 246, 252), 400, 175, 70, 150),
        ((255, 255, 255), 460, 225, 60, 130)]):
    for _ in range(34):
        x = rng.uniform(0, W); y = ybase + rng.uniform(-46, 30); r = rng.uniform(rmin, rmax)
        for ox in (-W, 0, W):
            d.ellipse([x+ox-r, y-r*0.42, x+ox+r, y+r*0.42], fill=(*col, alpha))
    # 云底阴影
    for _ in range(22):
        x = rng.uniform(0, W); y = ybase + rng.uniform(8, 44); r = rng.uniform(50, 120)
        for ox in (-W, 0, W):
            d.ellipse([x+ox-r, y-r*0.30, x+ox+r, y+r*0.30], fill=(150, 175, 205, 60))
img = img.filter(ImageFilter.GaussianBlur(3))
brush_strokes(img, 420, [(255, 255, 255), (205, 225, 242), (170, 198, 226)], (250, H), alpha=(10, 30))
save(img, "far_clouds.png")

# ---------- 太空：星点 + 星云，透明底 ----------
img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
neb = fbm(W, H, 77, 5, 3, 2)
arr = np.zeros((H, W, 4), dtype=np.uint8)
mask = np.clip((neb - 0.52) * 2.4, 0, 1)
arr[..., 0] = (70 * mask + 30 * mask ** 2).astype(np.uint8)
arr[..., 1] = (40 * mask).astype(np.uint8)
arr[..., 2] = (130 * mask + 40 * mask ** 2).astype(np.uint8)
arr[..., 3] = (mask * 120).astype(np.uint8)
img.alpha_composite(Image.fromarray(arr).filter(ImageFilter.GaussianBlur(6)))
d = ImageDraw.Draw(img)
for _ in range(520):
    x = rng.uniform(0, W); y = rng.uniform(0, H); r = rng.choice([0.7, 0.7, 1.1, 1.6, 2.3])
    c = rng.choice([(255,255,255), (190,220,255), (255,236,190)])
    a = rng.randint(90, 255)
    for ox in (-W, 0, W):
        d.ellipse([x+ox-r, y-r, x+ox+r, y+r], fill=(*c, a))
        if r > 1.5:  # 十字星芒
            d.line([x+ox-r*4, y, x+ox+r*4, y], fill=(*c, a//3), width=1)
            d.line([x+ox, y-r*4, x+ox, y+r*4], fill=(*c, a//3), width=1)
save(img, "far_stars.png")

# ---------- 海床沙岩平铺 ----------
n = fbm(W, 256, 31, 6, 8, 3)
arr = np.zeros((256, W, 4), dtype=np.uint8)
top = np.linspace(1.0, 0.45, 256)[:, None]
base = np.stack([52 + n * 60, 74 + n * 62, 72 + n * 48], axis=-1) * top[..., None]
arr[..., :3] = np.clip(base, 0, 255).astype(np.uint8); arr[..., 3] = 255
img = Image.fromarray(arr); d = ImageDraw.Draw(img)
for _ in range(900):  # 沙砾/贝壳碎
    x = rng.uniform(0, W); y = rng.uniform(0, 256); r = rng.uniform(1, 4.5)
    c = rng.choice([(150,170,150), (190,200,175), (90,115,110), (220,215,190), (70,95,95)])
    for ox in (-W, 0, W):
        d.ellipse([x+ox-r, y-r*0.6, x+ox+r, y+r*0.6], fill=(*c, rng.randint(90, 220)))
for _ in range(38):  # 岩块
    x = rng.uniform(0, W); y = rng.uniform(6, 90); r = rng.uniform(10, 34)
    for ox in (-W, 0, W):
        d.polygon([(x+ox-r, y+r*0.5), (x+ox-r*0.4, y-r*0.5), (x+ox+r*0.5, y-r*0.62),
                   (x+ox+r, y+r*0.4), (x+ox+r*0.3, y+r*0.62)], fill=(44, 66, 68, 235))
        d.line([x+ox-r*0.4, y-r*0.5, x+ox+r*0.5, y-r*0.62], fill=(140, 175, 165, 200), width=3)
brush_strokes(img, 700, [(120,150,135), (70,100,95), (170,190,165)], (0, 256), alpha=(10, 34))
# 顶部受光边
d = ImageDraw.Draw(img); d.rectangle([0, 0, W, 5], fill=(168, 205, 190, 255))
save(img, "sand_tile.png")
print("ALL_FAR_TEXTURES_DONE")

"""Gjeneron logon dhe imazhet e brendit të KosovaBnB (favicon, ikona PWA, og-image). Përdorim: python3 scripts/gen-brand.py"""
from PIL import Image, ImageDraw, ImageFont
import os
OUT = "public"
NAVY, BLUE, GOLD = (15, 31, 92), (27, 63, 181), (232, 167, 0)

def mark(size):
    """Shenja: mali + dielli mbi sfond gradient me qoshe të rrumbullakëta."""
    S = 4 * 512
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    grad = Image.new("RGBA", (S, S))
    gd = ImageDraw.Draw(grad)
    for i in range(2 * S):  # gradient diagonal
        t = i / (2 * S)
        c = tuple(int(BLUE[k] * (1 - t) + NAVY[k] * t) for k in range(3)) + (255,)
        gd.line([(i, 0), (0, i)], fill=c, width=2)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, S - 1, S - 1], radius=int(S * 0.22), fill=255)
    img.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(img)
    k = S / 512
    d.polygon([(p[0] * k, p[1] * k) for p in [(84, 392), (214, 188), (284, 290), (336, 220), (428, 392)]], fill=(255, 255, 255, 255))
    d.polygon([(p[0] * k, p[1] * k) for p in [(214, 188), (240, 228), (222, 236), (206, 220), (190, 232)]], fill=(214, 226, 255, 255))
    cx, cy, r = 370 * k, 150 * k, 34 * k
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=GOLD + (255,))
    return img.resize((size, size), Image.LANCZOS)

os.makedirs(OUT, exist_ok=True)
big = mark(512)
big.save(f"{OUT}/icon-512.png")
mark(192).save(f"{OUT}/icon-192.png")
mark(180).save(f"{OUT}/apple-touch-icon.png")
mark(48).save(f"{OUT}/favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])
mark(32).save(f"{OUT}/favicon-32.png")

# favicon.svg (vektorial, i njëjti dizajn)
open(f"{OUT}/favicon.svg", "w").write("""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1B3FB5"/><stop offset="1" stop-color="#0F1F5C"/></linearGradient></defs><rect width="512" height="512" rx="113" fill="url(#g)"/><polygon points="84,392 214,188 284,290 336,220 428,392" fill="#fff"/><polygon points="214,188 240,228 222,236 206,220 190,232" fill="#D6E2FF"/><circle cx="370" cy="150" r="34" fill="#E8A700"/></svg>
""")

# og-image 1200x630
W, H = 1200, 630
og = Image.new("RGB", (W, H), NAVY)
px = og.load()
for y in range(H):
    for x in range(W):
        t = (x / W * 0.6 + y / H * 0.4)
        px[x, y] = tuple(int(NAVY[k] * (1 - t) + BLUE[k] * t) for k in range(3))
d = ImageDraw.Draw(og, "RGBA")
d.ellipse([820, -220, 1420, 380], fill=(232, 167, 0, 60))
og.paste(mark(200), (80, 90), mark(200))
f = lambda n, s: ImageFont.truetype(f"/usr/share/fonts/opentype/inter/Inter-{n}.otf", s)
d.text((80, 340), "KosovaBnB", font=f("ExtraBold", 96), fill="white")
d.text((84, 460), "Vendbanime, eksperienca dhe shërbime në Kosovë", font=f("SemiBold", 38), fill=(255, 255, 255, 235))
d.text((84, 520), "Rezervo apartamente, vila dhe hotele. Paguaj në mbërritje.", font=f("Regular", 30), fill=(255, 255, 255, 190))
og.save(f"{OUT}/og-image.jpg", quality=88, optimize=True)
print("OK")

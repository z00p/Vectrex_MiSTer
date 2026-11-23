# SPDX-License-Identifier: GPL-2.0-or-later
"""Draw the VecDrive sunset overlay (846x1080 RGBA) for the core's Overlay Tools.

Same hardware-measured mapping as VecBreak: px = CX + x / KX, py = CY - y / KY.
Alpha: 255 solid print, 51 coloured filter, 0 clear. No anti-aliasing.

    python -I make_overlay.py [--fork | --checkpoint | --gator] [out.png]

    (default)      VecDrive.png: the game as built by default (since 10 Nov 2026 the checkpoint race)
    --fork         VecDrive_Fork.png: for builds with -DVD_NOCHECKPOINT (the time is added at the fork)
    --checkpoint   VecDrive_Checkpoint.png: the 9 Nov "VecDrive (Checkpoint)" entry's overlay (title VECDRIVE CHECKPOINT)
    --gator        GatorHighway.png: the -DVD_EDITION_GATOR build. The window and its bands are VecDrive's own (the
                   horizon is the same); only the printed border changes: a pink and teal neon-tube rim, palms in
                   the top corners, a gator in shades, a neon flamingo and a palm round the title.

v2 (9 Nov 2026, z00p: "reflect the new game behaviour, more bands on the road"):
  - the ground is seven bands that close up towards the horizon (perspective), hot pink at the horizon
    through violet and blue to teal at the bottom; the bands near the horizon are deep enough that the
    camera pitch on hills (about 11 px either way) and the skyline lift stay inside the glow;
  - the top lines say what the game does now: four phases, a fork at the end of each (pick a road), or
    in the Checkpoint version a checkpoint that adds time;
  - subtitle "UVMC2 and PiTrex on MiSTer".
10 Nov 2026: the checkpoint race is the default game, so the default overlay carries its line (title VECDRIVE).
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

W, H = 846, 1080
KX, CX = 41.4, 416
KY, CY = 41.5, 534
HORIZON = 2500                       # match vecdrive.c
F = 51                               # filter alpha

FRAME = (22, 8, 44, 255)
RIM = (255, 90, 60, 255)
TITLE = (255, 170, 40, 255)
SUB = (190, 150, 220, 255)
HINT = (255, 140, 190, 255)
SKY = [  # (top_y_from_horizon_px, colour) from the horizon upwards
    (40, (255, 140, 40)),            # orange glow at the horizon
    (100, (255, 80, 110)),           # coral
    (190, (220, 50, 170)),           # magenta
    (300, (140, 50, 210)),           # violet
    (9999, (60, 50, 190)),           # deep blue up to the top
]
# (depth_below_horizon_px, colour) downwards; the steps grow by about 1.55x, as rows of a flat road do
GROUND = [
    (16, (255, 110, 150)),           # hot pink, the far road
    (40, (235, 60, 170)),            # magenta
    (76, (190, 50, 200)),            # violet
    (132, (130, 60, 220)),           # indigo
    (218, (70, 90, 225)),            # blue
    (350, (40, 150, 215)),           # sky blue
    (9999, (40, 190, 190)),          # teal, the near road and the car
]


def px(x): return round(CX + x / KX)
def py(y): return round(CY - y / KY)


def font(size):
    for name in ("impact.ttf", "arialbd.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return ImageFont.load_default()


# Gator Highway's border (printed, alpha 255): night purple frame, neon tubes, Florida props
G_TEAL = (40, 210, 200, 255)
G_PINK = (255, 50, 160, 255)
G_PINK_HI = (255, 175, 220, 255)     # the lit centre of a neon tube
G_TITLE = (255, 205, 60, 255)
G_XII = (60, 235, 225, 255)
G_FROND = (40, 165, 105, 255)
G_TRUNK = (150, 95, 60, 255)
G_GATOR = (75, 170, 70, 255)
G_GATOR_DK = (30, 95, 40, 255)


def rim(d, win, gator):
    """the coloured rim round the window: VecDrive's single band, or Gator's neon tube (teal edge, pink tube with a lit centre)"""
    def ring(grow, r, col):
        d.rounded_rectangle((win[0] - grow, win[1] - grow, win[2] + grow, win[3] + grow), radius=r, fill=col)
    if not gator:
        ring(6, 30, RIM)
        return
    ring(8, 32, G_TEAL)
    ring(6, 30, G_PINK)
    ring(4, 29, G_PINK_HI)
    ring(2, 28, G_PINK)


def neon(d, pts, w=5):
    """a neon tube along pts: pink body, lit centre"""
    d.line(pts, fill=G_PINK, width=w, joint="curve")
    d.line(pts, fill=G_PINK_HI, width=max(1, w - 3), joint="curve")


def palm(d, bx, by, h, lean):
    """palm from its foot (bx, by): a curved trunk leaning by `lean` px, six drooping fronds"""
    tx, ty = bx + lean, by - h
    n = 8
    for i in range(n):                                  # trunk: thick at the foot, thin at the top, bowed
        t0, t1 = i / n, (i + 1) / n
        x0, x1 = bx + lean * t0 * t0, bx + lean * t1 * t1
        d.line((x0, by - h * t0, x1, by - h * t1), fill=G_TRUNK, width=round(6 - 3 * t0))
    for ang, ln, droop in ((160, 0.62, 0.55), (125, 0.5, 0.35), (95, 0.32, 0.1), (60, 0.5, 0.35), (20, 0.62, 0.55),
                           (-10, 0.45, 0.6)):
        a = math.radians(ang if lean >= 0 else 180 - ang)
        L = h * ln
        pts = [(tx + math.cos(a) * L * t, ty - math.sin(a) * L * t + droop * L * t * t) for t in (0, .25, .5, .75, 1)]
        d.line(pts, fill=G_FROND, width=4, joint="curve")
        for (x0, y0), (x1, y1) in zip(pts[1:], pts[2:]):  # leaflets hanging off each frond
            d.line((x0, y0, x0 + (x1 - x0) * 0.3, y0 + 5), fill=G_FROND, width=2)


def gator(d, x, y, L):
    """a gator lying flat, facing right, tail tip at (x, y) (its belly line), wearing shades"""
    def at(u, v): return (x + u * L, y - v * L)
    top = [(0, 0.01), (0.15, 0.03), (0.3, 0.055), (0.45, 0.085), (0.55, 0.11), (0.68, 0.115), (0.76, 0.09),
           (0.8, 0.095), (0.86, 0.105), (0.9, 0.08), (1.0, 0.045)]
    bottom = [(1.0, 0.02), (0.88, 0.0), (0.7, -0.01), (0.5, -0.01), (0.3, 0.0), (0.0, 0.0)]
    d.polygon([at(u, v) for u, v in top + bottom], fill=G_GATOR)
    for u in (0.5, 0.7):                                # stubby legs with toes
        d.polygon([at(u, 0.0), at(u + 0.05, 0.0), at(u + 0.07, -0.05), at(u - 0.01, -0.05)], fill=G_GATOR)
    for i in range(9):                                  # ridges along the back
        u = 0.22 + i * 0.055
        v = 0.03 + 0.08 * min(1, (u - 0.15) / 0.4)
        d.polygon([at(u, v - 0.005), at(u + 0.02, v + 0.03), at(u + 0.04, v - 0.005)], fill=G_GATOR_DK)
    d.line([at(0.86, 0.05), at(0.99, 0.035)], fill=G_GATOR_DK, width=2)   # mouth
    for i in range(5):                                  # a grin of teeth
        u = 0.875 + i * 0.024
        d.polygon([at(u, 0.048), at(u + 0.008, 0.03), at(u + 0.016, 0.046)], fill=(250, 250, 235, 255))
    d.rectangle([at(0.8, 0.118), at(0.885, 0.095)], fill=G_PINK)            # the shades
    d.line([at(0.76, 0.108), at(0.8, 0.108)], fill=G_PINK, width=2)


def flamingo(d, x, y, h):
    """neon flamingo on one leg, foot at (x, y), facing left"""
    def at(u, v): return (x + u * h, y - v * h)
    neon(d, [at(-0.04, 0), at(0.04, 0), at(0.04, 0.26), at(0.07, 0.44)], 4)       # foot and standing leg
    neon(d, [at(0.09, 0.44), at(0.24, 0.34), at(0.1, 0.3)], 4)                    # tucked leg
    d.ellipse([at(-0.2, 0.68), at(0.36, 0.42)], outline=G_PINK, width=4)          # body
    d.ellipse([at(-0.18, 0.66), at(0.34, 0.44)], outline=G_PINK_HI, width=1)
    neon(d, [at(0.34, 0.6), at(0.44, 0.66)], 4)                                   # tail
    neon(d, [at(-0.18, 0.6), at(-0.27, 0.68), at(-0.24, 0.78), at(-0.12, 0.84),  # S neck
             at(-0.08, 0.92), at(-0.13, 0.98)], 4)
    neon(d, [at(-0.13, 0.98), at(-0.25, 0.95), at(-0.28, 0.88)], 4)              # bill, tipped down


def gator_border(img, win):
    """everything Gator prints outside the window; drawn on its own layer, then clipped to the border so nothing
    can reach into the window (the beam must stay visible everywhere the game draws)"""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.fontmode = "1"

    palm(d, 14, 58, 50, 22)                             # top corners
    palm(d, W - 14, 58, 50, -22)

    def fit(text, size, room):
        while size > 10 and d.textlength(text, font=font(size)) > room:
            size -= 1
        return font(size)
    room = W - 2 * 92
    t1 = "STICK: STEER    BUTTON 1: GAS    BUTTON 2: BRAKE    BUTTON 3: SOUND"
    t2 = "5 PHASES  -  SUNSET CAUSEWAY TO CASINO MILE  -  PICK YOUR ROAD AT EACH FORK"
    d.text((W // 2, 18), t1, font=fit(t1, 19, room), fill=G_XII, anchor="mm")
    d.text((W // 2, 43), t2, font=fit(t2, 16, room), fill=(255, 140, 200, 255), anchor="mm")

    ft, fx = font(50), font(50)                         # title: GATOR HIGHWAY in gold over a pink glow, XII in teal
    a, b = "GATOR HIGHWAY ", "XII"
    wa, wb = d.textlength(a, font=ft), d.textlength(b, font=fx)
    x0, ty = W // 2 - (wa + wb) / 2, 1033
    d.text((x0 + 3, ty + 3), a, font=ft, fill=G_PINK, anchor="lm")
    d.text((x0, ty), a, font=ft, fill=G_TITLE, anchor="lm")
    d.text((x0 + wa + 3, ty + 3), b, font=fx, fill=(20, 120, 120, 255), anchor="lm")
    d.text((x0 + wa, ty), b, font=fx, fill=G_XII, anchor="lm")
    d.text((W // 2, H - 9), "UVMC2 and PiTrex on MiSTer", font=font(15), fill=SUB, anchor="mm")

    gator(d, 20, 1066, 175)
    flamingo(d, 705, 1074, 66)
    palm(d, 790, 1078, 60, 18)

    mask = Image.new("L", (W, H), 255)                  # clip: nothing printed inside the window
    ImageDraw.Draw(mask).rounded_rectangle(win, radius=26, fill=0)
    keep = Image.composite(layer, Image.new("RGBA", (W, H), (0, 0, 0, 0)), mask)
    return Image.alpha_composite(img, keep)


def main(out, kind):
    """kind: "default" (checkpoint race), "fork" (-DVD_NOCHECKPOINT), "checkpoint" (the 9 Nov variant entry) or "gator"
    (the Gator Highway XII edition)"""
    is_gator = kind == "gator"
    img = Image.new("RGBA", (W, H), FRAME)
    d = ImageDraw.Draw(img)
    d.fontmode = "1"
    win = (14, 64, W - 14, 996)
    rim(d, win, is_gator)
    d.rounded_rectangle(win, radius=26, fill=(0, 0, 0, 0))

    hz = py(HORIZON)
    lo = hz
    for top, col in SKY:                            # bands upwards from the horizon
        hi = max(win[1], hz - top)
        d.rectangle((win[0], hi, win[2], lo - 1), fill=col + (F,))
        lo = hi
        if hi == win[1]:
            break
    lo = hz
    for depth, col in GROUND:                       # bands downwards
        hi = min(win[3], hz + depth)
        d.rectangle((win[0], lo, win[2], hi), fill=col + (F,))
        lo = hi + 1
        if hi == win[3]:
            break
    # re-cut the rounded window corners the bands painted over
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).rounded_rectangle(win, radius=26, fill=255)
    frame_layer = Image.new("RGBA", (W, H), FRAME)
    rim_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    rim(ImageDraw.Draw(rim_layer), win, is_gator)
    outside = Image.alpha_composite(frame_layer, rim_layer)
    img = Image.composite(img, outside, mask)
    if is_gator:
        img = gator_border(img, win)
        img.save(out)
        print(f"{out}: {W}x{H}, {len(img.getcolors(1 << 16))} colours, horizon row {hz}")
        return
    d = ImageDraw.Draw(img)
    d.fontmode = "1"

    variant = kind == "checkpoint"
    title = "VECDRIVE CHECKPOINT" if variant else "VECDRIVE"
    d.text((W // 2, (win[3] + H) // 2 - 12), title, font=font(54 if variant else 62), fill=TITLE, anchor="mm")
    d.text((W // 2, H - 10), "UVMC2 and PiTrex on MiSTer", font=font(17), fill=SUB, anchor="mm")
    d.text((W // 2, 18), "STICK: STEER    BUTTON 1: GAS    BUTTON 2: BRAKE", font=font(19), fill=SUB, anchor="mm")
    hint = ("4 PHASES  -  AT EACH FORK, STEER LEFT OR RIGHT TO PICK THE NEXT STAGE" if kind == "fork"
            else "4 PHASES  -  PICK YOUR ROAD AT EACH FORK, THEN REACH THE CHECKPOINT FOR TIME")
    d.text((W // 2, 43), hint, font=font(16), fill=HINT, anchor="mm")

    img.save(out)
    print(f"{out}: {W}x{H}, {len(img.getcolors(1 << 16))} colours, horizon row {hz}")


if __name__ == "__main__":
    a = sys.argv[1:]
    kind = "checkpoint" if "--checkpoint" in a else "fork" if "--fork" in a else "gator" if "--gator" in a else "default"
    a = [v for v in a if v not in ("--checkpoint", "--fork", "--gator")]
    name = {"default": "VecDrive.png", "fork": "VecDrive_Fork.png", "checkpoint": "VecDrive_Checkpoint.png",
            "gator": "GatorHighway.png"}[kind]
    main(a[0] if a else str(Path(__file__).with_name(name)), kind)

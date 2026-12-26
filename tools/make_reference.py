"""Reference pictures from which a hero is modelled (CLAUDE.md, "Reference pictures"): review/reference/<hero>/front.png, side.png, back.png, and one picture for
each thing the hero holds. Flat views at one scale, soles on one line, hands empty, on one colour the hero does not wear. In side.png the hero faces right.
uv run --with numpy --with opencv-python-headless python tools/make_reference.py [hero ...]"""
import os, sys
import cast_lib, icon_lib as L
from cast_lib import *
W, H, TALL = (1200, 1500, 1.25) if "DRAFT" not in os.environ else (400, 500, 1.25)            # the same frame for every view: 100 units wide, 125 high, soles at y = 118
VIEWS, GROUND = {}, dict(ngubu="58b46e", tonton="86c070", dieudonne="5cb8a0", merveille="e8a8b0", pelejo="6aa8e8", bufeo="4aa872", kapi="6a9ad8", lorita="9a86d8", eusebio="d8a0c8", casimiro="8ac890", zoraida="b8b4e0", shapi="e0a8a0", aurelia="9ab8e8", bea="7cc070")
def view(hero, name):
    def deco(f): VIEWS.setdefault(hero, {})[name] = f; return f
    return deco
class Plain(Icon):
    def __init__(s, c): super().__init__(c, c, "plain"); s.c = np.broadcast_to(rgb(c), s.c.shape).copy()
    def put(s, *a, **k): k["drop"] = False; k.setdefault("shine", .15); return super().put(*a, **k)       # nothing casts a shadow here
    def done(s): return (cv2.resize(np.clip(s.c, 0, 1), (W, H), interpolation=cv2.INTER_AREA) * 255 + .5).astype(np.uint8)

# ---------------------------------------------------------------- Ngubu, who is his own ferry: a hippo with a captain's cap and tyres for fenders
HIDE, LO, PALE_, PK, NAIL, ROPE, HOLE, GOLD = "8a86a8", "6a6890", "b8a8bc", "f0a0a8", "f0e4d8", "e8c890", "3a3458", "ffc93c"
def tyre_(s, x, y, a=10.4):
    b = 10.4; s.put(oval(x, y, a, b), "2c2c40", fat=4.4 * a / b, cut=oval(x, y, 4.8 * a / b, 4.8), shine=.4)
    [s.flat(tape(pts(*[(x + a / b * r * np.cos(t), y + r * np.sin(t)) for r in (8.6, 10)]), 1), "5a5a78", .9) for t in np.arange(0, 6.2, .52)]; s.put(limb((x, y - 9), (x, y - 13.5), w=(3 * max(a / b, .6),) * 3), ROPE, fat=1.4, ink=1)
def rope(s, x0, x1, dip):
    n = np.linspace(0, 1, 9); up = smooth(*[(x0 + (x1 - x0) * t, 78 + dip * np.sin(np.pi * t)) for t in n], closed=False); s.put(np.vstack([up, up[::-1] + (0, 4.6)]), ROPE, fat=2.2, ink=1.2)
    [s.flat(tape(pts((x, 78.4 + dip * np.sin(np.pi * (x - x0) / (x1 - x0))), (x + 2.2, 82.2 + dip * np.sin(np.pi * (x + 2.2 - x0) / (x1 - x0)))), .8), "8a6a34", .8) for x in np.arange(x0 + 3, x1 - 3, 5)]
def foot(s, x, wide, nails): s.put(smooth((x - wide, 100), (x + wide, 100), (x + wide * 1.06, 114), (x + wide * .9, 118), (x - wide * .9, 118), (x - wide * 1.06, 114)), HIDE, fat=7, low=LO); [s.put(oval(x + d, 115.6, 2.9, 2.4), NAIL, fat=2, ink=1) for d in nails]
def arm(s, k, nails=True, thumb=1):
    """k: 1 for the arm on the right of the picture. Straight, 40 degrees off the body, palm to the thigh."""
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(69), 63), (X(83), 77), (X(91), 88), w=(18, 15.5, 13)), HIDE, fat=7, low=LO); s.put(smooth((X(86), 84), (X(94), 80), (X(99), 88), (X(98), 97), (X(91), 98.5), (X(86), 92)), HIDE, fat=5, low=LO, ink=1.3)
    s.put(limb((X(88), 86), (X(85.4), 91), (X(86.4), 95), w=(4.4, 4.2, 3.6)), HIDE, fat=2, ink=1)
    if nails: [s.put(oval(X(91.4 + 2.9 * i), 97.6 - .5 * i, 1.7, 1.9), NAIL, fat=1.4, ink=.8) for i in range(3)]
def cap(s, x, w, badge=None, peak=0):
    """w: half its width; peak: how far the visor stands out to the right"""
    s.put(smooth((x - w * .86, 17), (x - w, 10), (x - w * .5, 7), (x, 6.4), (x + w * .5, 7), (x + w, 10), (x + w * .86, 17), (x, 19)), "fffaf0", fat=5, low="e4e0ee"); s.put(smooth((x - w * .92, 15.6), (x, 17.4), (x + w * .92, 15.6), (x + w * .94, 20.4), (x, 22.6), (x - w * .94, 20.4)), "24407a", fat=2.4, ink=1.1)
    if peak: s.put(smooth((x + w * .70, 18.6), (x + w + peak, 21.6), (x + w + peak * .9, 23.4), (x + w * .66, 22.6)), "1a2c58", fat=1.6, ink=1.1)
    if badge is not None: s.put(oval(badge, 18.6, 2.5), GOLD, fat=2, ink=.8)

@view("ngubu", "front")
def _(s):
    [foot(s, x, 9.6, (-6, 0, 6)) for x in (35, 65)]; [arm(s, k) for k in (-1, 1)]
    s.put(smooth((27, 58), (50, 52), (73, 58), (83, 76), (82, 95), (68, 106), (50, 108), (32, 106), (18, 95), (17, 76)), HIDE, fat=24, low=LO); s.flat(smooth((34, 72), (50, 69), (66, 72), (71, 90), (60, 103.5), (40, 103.5), (29, 90)), PALE_, .8, s.last)
    rope(s, 17.4, 82.6, 6); tyre_(s, 24.5, 94, 7.4); tyre_(s, 75.5, 94, 7.4); tyre_(s, 50, 97)
    [s.put(oval(x, 21, 5, 5.4), HIDE, fat=4) or s.flat(oval(x, 21.4, 2.6, 3), PK) for x in (29.5, 70.5)]; s.put(smooth((29, 34), (34, 22), (50, 18), (66, 22), (71, 34), (74, 46), (26, 46)), HIDE, fat=12)
    s.put(smooth((23, 56), (24, 49), (50, 48), (76, 49), (77, 56), (68, 65), (50, 67.5), (32, 65)), HIDE, fat=8, low=LO)      # the lower jaw, shut
    s.put(smooth((18, 47), (25, 39), (37, 37), (50, 39.5), (63, 37), (75, 39), (82, 47), (80, 56), (68, 58.4), (50, 56), (32, 58.4), (20, 56)), HIDE, fat=9)
    [s.put(oval(x, 44, 3.6, 2.6, d), HOLE, fat=2, ink=.9, shine=0) for x, d in ((34, -16), (66, 16))]; [s.flat(oval(x, y, .8), LO) for x, y in ((26, 50), (29, 52.4), (24, 47), (74, 50), (71, 52.4), (76, 47))]; [s.put(smooth((x - 1.6, 55.6), (x + 1.6, 55.6), (x + 1.2, 61), (x - 1.2, 61)), "fff6e0", fat=2, ink=1) for x in (37, 63)]
    [lids(s, eye(s, x, 30, 3.8, (0, .3), iris="6a3a1c"), x, 30, 3.8, HIDE, .28, 0, t) for x, t in ((40, 10), (60, -10))]; cap(s, 50, 15, 50)
    s.put(smooth((35.4, 20.2), (50, 22.4), (64.6, 20.2), (66, 23.4), (50, 26), (34, 23.4)), "1a2c58", fat=1.6, ink=1.1)

@view("ngubu", "side")
def _(s):
    s.put(limb((25, 84), (19.6, 88), (19.4, 93), w=(3.6, 3, 2.4)), HIDE, fat=1.6, ink=1.2); s.put(oval(19.4, 94.4, 2.3, 2.8), LO, fat=1.6, ink=1)      # the tail
    foot(s, 50, 10.4, (3.4, 8.6)); s.put(smooth((32, 60), (48, 54), (63, 58), (75, 72), (78, 88), (70, 103), (52, 107), (34, 104), (24, 92), (24, 74)), HIDE, fat=24, low=LO); s.flat(smooth((69, 66), (90, 66), (90, 104), (64, 104), (71, 90)), PALE_, .8, s.last)
    rope(s, 23.6, 77.4, 3); s.put(box(77.4, 86.6, 84.4, 107.4, 3.2), "2c2c40", fat=3); [s.flat(box(78.2, y, 83.6, y + .9, .3), "5a5a78", .9) for y in np.arange(89, 106, 2.6)]; s.put(limb((80, 88), (77.4, 81.6), w=(3, 3, 3)), ROPE, fat=1.4, ink=1); tyre_(s, 64.5, 94, 7.4)
    s.put(oval(40.5, 21, 3.6, 5.4, -14), HIDE, fat=4) or s.flat(oval(41.2, 21.4, 1.9, 3.2, -14), PK)
    s.put(smooth((36, 58), (33, 44), (35, 28), (44, 19.6), (56, 19), (66, 27), (72, 40), (70, 58), (54, 62)), HIDE, fat=12)
    s.put(smooth((50, 54), (66, 50), (88, 50), (91.4, 56), (84, 65), (66, 67.5), (48, 63)), HIDE, fat=8, low=LO); s.put(smooth((58, 46), (66, 39), (80, 37), (91, 40), (96, 48), (93, 56), (82, 58.4), (66, 57), (56, 54)), HIDE, fat=9)
    s.put(oval(86, 42.6, 3.4, 2.2, 24), HOLE, fat=2, ink=.9, shine=0); [s.flat(oval(x, y, .8), LO) for x, y in ((85, 51), (88.6, 49), (81.6, 52.6))]; s.put(smooth((84.4, 56.6), (87.6, 56), (87, 61.4), (84.8, 61.4)), "fff6e0", fat=2, ink=1)
    lids(s, eye(s, 61, 30, 3.3, (.5, .3), iris="6a3a1c"), 61, 30, 3.3, HIDE, .28, 0, 8); cap(s, 51, 14, None, 8); s.put(oval(64.4, 18.4, 1.2, 2.5), GOLD, fat=1.4, ink=.8)
    s.put(limb((46, 64), (45.4, 78), (47, 90), w=(18, 15.5, 13)), HIDE, fat=7, low=LO); s.put(smooth((40.6, 86), (53, 86), (54.6, 94), (51, 99), (43, 99), (39.6, 94)), HIDE, fat=5, low=LO, ink=1.3); s.put(limb((51, 88), (55, 92), (54.6, 96), w=(4.4, 4.2, 3.6)), HIDE, fat=2, ink=1); [s.put(oval(x, 98, 1.9, 1.8), NAIL, fat=1.4, ink=.8) for x in (43.4, 47, 50.6)]

@view("ngubu", "back")
def _(s):
    [tyre_(s, x, 94, 5.0) for x in (18.6, 81.4)]; [foot(s, x, 9.6, ()) for x in (35, 65)]; [arm(s, k) for k in (-1, 1)]
    s.put(smooth((27, 58), (50, 52), (73, 58), (83, 76), (82, 95), (68, 106), (50, 108), (32, 106), (18, 95), (17, 76)), HIDE, fat=24, low=LO); rope(s, 17.4, 82.6, 6); s.put([oval(50, 85.6, 3.4, 3), limb((50, 85), (45, 91), w=(3, 3, 2.4)), limb((50, 85), (55.4, 90), w=(3, 3, 2.4))], ROPE, fat=1.6, ink=1.1)
    s.put(limb((50, 89), (50.6, 95), (49.6, 100), w=(3.8, 3.2, 2.4)), HIDE, fat=1.6, ink=1.2); s.put(oval(49.6, 101.4, 2.6, 2.9), LO, fat=1.6, ink=1); [s.flat(tape(d, .4, 1.1, .4), LO, .8) for d in ("M 36 68 C 44 72 56 72 64 68", "M 40 62 C 46 65 54 65 60 62")]
    s.put(smooth((18, 47), (25, 40), (75, 40), (82, 47), (80, 56), (66, 60), (34, 60), (20, 56)), HIDE, fat=9, low=LO)      # the muzzle is wider than the head and shows from behind
    [s.put(oval(x, 21, 5, 5.4), HIDE, fat=4) for x in (29.5, 70.5)]; s.put(smooth((29, 34), (34, 22), (50, 18), (66, 22), (71, 34), (73, 50), (64, 61), (36, 61), (27, 50)), HIDE, fat=14, low=LO); cap(s, 50, 15)

@view("ngubu", "bird")
def _(s):
    s.put(smooth((24, 58), (34, 40), (52, 36), (62, 50), (82, 58), (64, 70), (38, 74)), "ffd24a", fat=12, low="f0a030"); s.put(smooth((44, 54), (60, 56), (74, 62), (58, 68), (44, 64)), "f0a030", fat=5, ink=1.4); s.put(pts((25, 46), (25, 57), (6, 53)), "f0442e", fat=5); s.put(oval(36, 49, 3), "140a10", ink=.6, fat=1); s.flat(oval(35.2, 48, 1), "ffffff")
    [s.put(limb((x, 73), (x - 1, 86), w=(2.2, 2.2, 2.2)), "8a4a20", ink=1.2, fat=1) or [s.put(limb((x - 1, 86), (x + d, 90), w=(1.8, 1.8, 1.5)), "8a4a20", ink=1, fat=1) for d in (-6, -1, 4)] for x in (45, 55)]
@view("ngubu", "pole")
def _(s): s.put(limb((50, 6), (50, 60), (50, 118), w=(3.8, 3.8, 3.6)), "e8b468", fat=1.8, ink=1.2); s.put(limb((50, 100), (50, 118), w=(4.8, 4.8, 4.6)), "b8bccc", fat=2, ink=1.2); [s.flat(tape(pts((49.2, y), (49.6, y + 9)), .5), "a87434", .7) for y in (14, 33, 52, 74)]
@view("ngubu", "ticket")
def _(s): s.put(box(16, 44, 84, 80, 4), "ffd84a", fat=3, cut=[oval(16, 62, 5), oval(84, 62, 5)]); [s.put(box(28, y, x, y + 4.4, 2), "a8541a", ink=0, fat=1) for y, x in ((53, 72), (62, 60), (71, 66))]

# ---------------------------------------------------------------- Pelejo, who delivers: a sloth with a crash helmet and a box on his back. Arms down to his knees, legs like an afterthought
FUR, FLO, PALEF, CLAW, HELM, BOX_, BUCK, RED = "a88662", "6a4e42", "f0dcb8", "fff0d0", "ffd62e", "f0442e", "39405a", "f03a2a"
def paw(s, x, k, side=False):
    """k: which way his toes point in the picture; seen from the side they all point to the right"""
    s.put(smooth((x - 7, 100), (x + 7, 100), (x + 8, 111), (x + 7, 117), (x - 7, 117), (x - 8, 111)), FUR, fat=6, low=FLO)
    [s.put(limb((x + d, y), (x + d * 1.16 + (3 if side else 0), y + 1.8), (x + d * 1.2 + (5.4 if side else 0), 118), w=(4, 3.2, 1.6)), CLAW, fat=1.6, ink=1) for d, y in (((6.4, 112.6), (2, 114.6)) if side else ((-5, 114.4), (0, 114.4), (5, 114.4)))]
def longarm(s, k, claws=True):
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(66), 58), (X(80), 72), (X(87), 88), w=(15, 13.5, 11.5)), FUR, fat=6.5, low=FLO)
    [s.put(limb((X(84.4 + 3.6 * i), 92), (X(85.4 + 3.8 * i), 98.4), (X(84.6 + 3.5 * i), 104), w=(3.6, 3, 1.4)), CLAW, fat=1.6, ink=1) for i in range(3)]; s.put(oval(X(87.8), 90, 6.2, 5.6), FUR, fat=5, low=FLO, ink=1.2)
def moss(s, spots): [s.flat(smooth(*[(x + r * np.cos(a) * (1 + .2 * np.sin(3 * a)), y + r * .8 * np.sin(a)) for a in np.linspace(0, 6.0, 9)]), "7aa84a", .85, s.last) for x, y, r in spots]
def tufts(s, seed, x0, x1, y0, y1, n=60):
    g = np.random.default_rng(seed); [s.flat(tape(pts((x, y), (x + dx, y + 3.8)), .3, 1.0, .2), c, .5, s.last) for x, y, dx, c in zip(g.uniform(x0, x1, n), g.uniform(y0, y1, n), g.uniform(-1.4, 1.4, n), g.choice(["5a4038", "d0b088"], n))]
@view("pelejo", "front")
def _(s):
    s.put(box(25, 40, 75, 84, 4), BOX_, fat=5, low="a01c24"); [paw(s, x, 0) for x in (39, 61)]; [longarm(s, k) for k in (-1, 1)]
    s.put(smooth((32, 54), (50, 48), (68, 54), (75, 72), (72, 92), (60, 104), (40, 104), (28, 92), (25, 72)), FUR, fat=20, low=FLO); s.flat(smooth((39, 60), (50, 57), (61, 60), (65, 77), (59, 96), (50, 99), (41, 96), (35, 77)), PALEF, .9, s.last); tufts(s, 2, 27, 73, 54, 100); moss(s, ((30, 88, 3.4), (69, 92, 2.6)))
    [s.put(tape(d, 4.6), "ffd24a", fat=2, ink=1.1) for d in ("M 35 53 C 37 66 35 80 30 92", "M 65 53 C 63 66 65 80 70 92")]; [s.put(box(x - 3.6, 69, x + 3.6, 74.4, 1), BUCK, fat=1.4, ink=.8) for x in (36.4, 63.6)]
    s.put(smooth((26, 35), (31, 19), (50, 13), (69, 19), (74, 35), (67, 49), (50, 55), (33, 49)), FUR, fat=14, low=FLO); f = s.put(smooth((32, 35), (38, 27), (50, 29), (62, 27), (68, 35), (63, 46), (50, 51), (37, 46)), PALEF, fat=8, ink=.8, low="d8b890")
    [s.flat(smooth((50 + k * 5, 34), (50 + k * 11, 31), (50 + k * 18, 37), (50 + k * 18, 42), (50 + k * 12, 40)), "6a4438", .95, f) for k in (-1, 1)]; [lids(s, eye(s, x, 35.4, 3.6, (0, .3), iris="3a2214"), x, 35.4, 3.6, "8a5e4a", .5, 0, t) for x, t in ((40.4, 6), (59.6, -6))]
    s.put(smooth((45, 37), (50, 35.6), (55, 37), (54, 41), (50, 42.6), (46, 41)), "3a2430", fat=2.6, ink=.6, shine=.9); s.flat(tape("M 38 43 C 43 47.6 57 47.6 62 43", .8, 1.4, .8), "4a2428")
    s.put(smooth((25, 28), (30, 13), (50, 6.4), (70, 13), (75, 28), (62, 24), (50, 23), (38, 24)), HELM, fat=9, low="e08a14"); s.put(smooth((46, 6.8), (54, 6.8), (54.6, 23), (45.4, 23)), RED, fat=3, ink=.8); [s.put(limb((50 + k * 23.4, 28), (50 + k * 22, 43), (50 + k * 10, 53.6), w=(2, 2, 2)), BUCK, fat=1, ink=.7) for k in (-1, 1)]; s.put(box(44.6, 51.6, 55.4, 56, 1.6), BUCK, fat=1.6, ink=.8)
@view("pelejo", "side")
def _(s):
    s.put(box(8, 40, 32, 84, 4), BOX_, fat=5, low="a01c24"); s.put(box(10.4, 36.6, 30, 41.4, 1.6), "fffaf0", fat=2, ink=1); paw(s, 48, 1, True)
    s.put(smooth((36, 54), (49, 49), (60, 54), (68, 72), (68, 90), (60, 103), (42, 104), (32, 92), (30, 72)), FUR, fat=20, low=FLO); s.flat(smooth((61, 58), (80, 58), (80, 100), (58, 100), (63, 82)), PALEF, .9, s.last); tufts(s, 3, 32, 62, 54, 100); moss(s, ((40, 92, 3.2),))
    s.put(tape("M 35 54 C 46 47 59 51 60 64 C 60 78 48 86 33 84", 4.6), "ffd24a", fat=2, ink=1.1)
    s.put(smooth((29, 35), (32, 20), (47, 13), (61, 19), (67, 33), (69, 42), (62, 50), (46, 54), (33, 48)), FUR, fat=14, low=FLO); f = s.put(smooth((54, 28), (64, 28), (68, 34), (74, 39), (74, 45), (66, 50), (56, 49), (51, 40)), PALEF, fat=7, ink=.8, low="d8b890")
    s.flat(smooth((62, 32), (58, 31), (51, 38), (51, 43), (56, 41)), "6a4438", .95, f); lids(s, eye(s, 61, 35.4, 3.3, (.5, .3), iris="3a2214"), 61, 35.4, 3.3, "8a5e4a", .5, 0, 5); s.put(smooth((71, 36.4), (75.4, 37.4), (75.6, 41), (72, 42)), "3a2430", fat=2, ink=.6, shine=.9); s.flat(tape("M 73 45 C 69 47.6 65 47 62.6 44.6", .8, 1.2, .8), "4a2428")
    s.put(smooth((27, 30), (30, 14), (47, 6.4), (63, 12), (69, 27), (56, 26), (50, 32), (38, 34)), HELM, fat=9, low="e08a14"); s.put(tape("M 30 15 C 37 7.4 58 5.4 66 18", 3), RED, fat=2, ink=.8); s.put(limb((49, 31), (52, 44), (60, 53), w=(2, 2, 2)), BUCK, fat=1, ink=.7)
    s.put(limb((47, 59), (47, 74), (49, 89), w=(15, 13.5, 11.5)), FUR, fat=6.5, low=FLO); [s.put(limb((45.4 + 3.6 * i, 92), (47.4 + 3.6 * i, 98.4), (48 + 3.6 * i, 104), w=(3.6, 3, 1.4)), CLAW, fat=1.6, ink=1) for i in range(3)]; s.put(oval(49, 90, 6.4, 5.6), FUR, fat=5, low=FLO, ink=1.2)
@view("pelejo", "back")
def _(s):
    [paw(s, x, 0) for x in (39, 61)]; [longarm(s, k) for k in (-1, 1)]; s.put(smooth((32, 54), (50, 48), (68, 54), (75, 72), (72, 92), (60, 104), (40, 104), (28, 92), (25, 72)), FUR, fat=20, low=FLO); tufts(s, 4, 27, 73, 84, 101, 40); moss(s, ((34, 94, 3.6), (62, 97, 3), (70, 88, 2.4)))
    s.put(smooth((26, 35), (31, 19), (50, 13), (69, 19), (74, 35), (67, 49), (50, 55), (33, 49)), FUR, fat=14, low=FLO); s.put(smooth((25, 30), (30, 13), (50, 6.4), (70, 13), (75, 30), (68, 40), (50, 43), (32, 40)), HELM, fat=9, low="e08a14"); s.put(smooth((46, 6.8), (54, 6.8), (54.6, 42.4), (45.4, 42.4)), RED, fat=3, ink=.8)
    s.put(box(25, 40, 75, 84, 4), BOX_, fat=5, low="a01c24"); s.put(box(26.4, 36.8, 73.6, 43, 1.6), "fffaf0", fat=2, ink=1); s.put(oval(50, 63, 12), "fffaf0", fat=2, ink=1.2); s.flat([tape("M 50 63 L 50 54.6", 1.8), tape("M 50 63 L 55.6 65.6", 1.8)], "2a2030"); [s.flat(oval(50 + 9.6 * np.cos(a), 63 + 9.6 * np.sin(a), .8), "2a2030") for a in np.arange(0, 6.2, np.pi / 2)]
@view("pelejo", "parcel")
def _(s): s.put(box(14, 34, 86, 90, 3), "e0a860", fat=5, low="a8703a"); s.put(box(42, 34, 58, 90, 0), "fff0c8", fat=1, ink=.8); s.put(box(14, 54, 86, 64, 0), "f03a2a", fat=1, ink=.8); s.put(box(20, 70, 38, 84, 1), "fffaf0", fat=1, ink=.8); [s.flat(tape(pts((22.6, y), (x, y)), .8), "2a2030") for y, x in ((74, 35), (77.4, 32), (80.6, 34))]

# ---------------------------------------------------------------- Señor Bufeo, who is certainly not a dolphin: a linen suit, a hat that never comes off, and what sticks out of the jacket behind
DOL, DEEP, LINEN, LSH, HAT_, BAND, SHOE, CHIEF = "ff9ab0", "e0607e", "fffaf0", "c8bcd4", "ffeec4", "4a1838", "8a4a2a", "e8323a"
def shoe(s, x, k, side=False):
    q = ((x - 8, 108), (x + 7, 107), (x + 18, 112), (x + 19, 118), (x - 8, 118)) if side else ((x - 6.4 + k, 106), (x + 6.4 + k, 106), (x + 8 + 2 * k, 113), (x + 7 + 2 * k, 118), (x - 7 + 2 * k, 118), (x - 8 + 2 * k, 113)); s.put(smooth(*q), SHOE, fat=5, low="5a2a1a"); s.put(box(x - 8, 116.4, x + (18 if side else 7.6) + (0 if side else 2 * k), 118.4, .8), "fff4e0", fat=1, ink=.8)
def trouser(s, x, k=0): s.put(smooth((x - 8.4, 84), (x + 8.4, 84), (x + 8 + k, 104), (x + 7.4 + k, 110), (x - 7.4 + k, 110), (x - 8 + k, 104)), LINEN, fat=7, low=LSH)
def sleeve(s, k):
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(66), 56), (X(77), 70), (X(84), 84), w=(14, 12.5, 11)), LINEN, fat=6, low=LSH); s.put(limb((X(83), 82.6), (X(85), 86.6), w=(12, 12)), "fffdf8", fat=2, ink=1.1)
    s.put(smooth((X(81), 87), (X(88), 85), (X(92), 91), (X(91), 98), (X(85), 100), (X(81), 95)), DOL, fat=4, low=DEEP, ink=1.3); [s.flat(tape(pts((X(84.4 + 2.5 * i), 94 - .5 * i), (X(85 + 2.4 * i), 99 - .7 * i)), .7), "a83a5e", .8) for i in range(3)]; s.put(limb((X(82), 88), (X(79.4), 92), (X(80.4), 95.6), w=(4, 3.8, 3)), DOL, fat=2, ink=1)
def fluke(s, x, w): s.put(smooth((x, 80), (x - w * .5, 75), (x - w, 76), (x - w * .9, 82), (x - w * .4, 87), (x, 87.6), (x + w * .4, 87), (x + w * .9, 82), (x + w, 76), (x + w * .5, 75)), DOL, fat=6, low=DEEP)
def hat(s, x, w, brim, side=False):
    s.put(smooth((x - w, 22), (x - w * .92, 9), (x - w * .4, 5), (x, 7.4), (x + w * .4, 5), (x + w * .92, 9), (x + w, 22)), HAT_, fat=8, low="d8b880"); s.put(smooth((x - w * 1.02, 16.4), (x, 18), (x + w * 1.02, 16.4), (x + w * 1.04, 22), (x, 23.6), (x - w * 1.04, 22)), BAND, fat=2.6, ink=1)
    s.put(smooth((x - brim, 20.6), (x - brim * .6, 21.6), (x, 23), (x + brim * .6, 21.6), (x + brim, 20.6), (x + brim * .94, 24), (x + brim * .5, 26.6), (x, 27.4), (x - brim * .5, 26.6), (x - brim * .94, 24)), HAT_, fat=3, low="d8b880")
@view("bufeo", "front")
def _(s):
    fluke(s, 50, 38); [(trouser(s, 50 + 10 * k, k), shoe(s, 50 + 10 * k, k)) for k in (-1, 1)]; [sleeve(s, k) for k in (-1, 1)]
    s.put(smooth((34, 50), (50, 46), (66, 50), (72, 66), (73, 84), (68, 95), (50, 93), (32, 95), (27, 84), (28, 66)), LINEN, fat=16, low=LSH); shirt = s.put(smooth((42, 48), (58, 48), (56, 66), (50, 84), (44, 66)), "ff6a9a", fat=5, low="c42a6a", ink=1.1); [s.flat(oval(x, y, 1.5), "ffd0e0", .9, shirt) for x, y in ((47, 60), (53, 66), (49, 72), (54, 58), (50, 78))]
    [s.put(smooth((50 + k * 8.4, 47), (50 + k * 6, 60), (50 + k * .6, 84), (50 + k * 5, 87), (50 + k * 15, 66), (50 + k * 14, 51)), LINEN, fat=4, ink=1.1, low=LSH) for k in (-1, 1)]; [s.put(oval(53, y, 1.5), SHOE, fat=1.2, ink=.8) for y in (86.4, 91)]; s.put(smooth((57, 63), (65, 61.6), (65.6, 64.2), (57.6, 65.8)), "fffdf8", fat=1.6, ink=1)
    s.put(smooth((32, 40), (33, 27), (41, 20), (50, 18), (59, 20), (67, 27), (68, 40), (61, 50), (50, 53), (39, 50)), DOL, fat=15, low="f07a98"); s.put(smooth((39, 44), (42, 37), (50, 35), (58, 37), (61, 44), (57, 51), (50, 53), (43, 51)), DOL, fat=8, low="f58aa4"); s.flat(tape("M 40.4 45.4 C 44 50 56 50 59.6 45.4", .9, 1.5, .9), INK)
    [lids(s, eye(s, x, 33, 3.7, (0, .2), iris="3a78c8"), x, 33, 3.7, "f58aa4", .30, 0, t) for x, t in ((36.6, 8), (63.4, -8))]; s.put([smooth((40.6, 40.6), (45, 38), (50, 39.6), (55, 38), (59.4, 40.6), (54, 42.4), (50, 41.6), (46, 42.4))], BAND, fat=2, ink=.8)
    s.put(smooth((36, 50), (50, 54.6), (64, 50), (65, 54), (50, 59.4), (35, 54)), CHIEF, fat=3, ink=1.3); s.put([smooth((49, 57), (42, 60), (42, 67), (48, 64)), smooth((51, 57), (58, 60), (58, 67), (52, 64))], CHIEF, fat=2.4, ink=1.2); s.put(oval(50, 57.4, 2.8), "b81c22", fat=2, ink=1.1); hat(s, 50, 16, 29)
@view("bufeo", "side")
def _(s):
    s.put(limb((38, 86), (24, 95), (12, 90), w=(15, 10, 6)), DOL, fat=7, low=DEEP); s.put(smooth((15, 92), (10, 84), (3, 77), (2, 82), (5, 89), (3, 96), (9, 97), (17, 95)), DOL, fat=5, low=DEEP); trouser(s, 49); shoe(s, 49, 0, True)
    s.put(smooth((37, 51), (49, 46), (59, 51), (67, 66), (68, 84), (64, 94), (48, 93), (32, 96), (30, 84), (32, 66)), LINEN, fat=16, low=LSH); s.put(smooth((57, 50), (62, 56), (67, 68), (67.6, 82), (64, 74), (59, 62)), "ff6a9a", fat=3, low="c42a6a", ink=1)
    s.put(smooth((34, 40), (35, 27), (43, 20), (53, 18.6), (62, 22), (66, 32), (67, 44), (60, 51), (48, 53), (38, 50)), DOL, fat=15, low="f07a98"); s.put(smooth((58, 34), (66, 34), (78, 36), (92, 36.6), (96, 40), (94, 43.6), (80, 45), (62, 46), (56, 41)), DOL, fat=7, low="f58aa4"); s.put(smooth((58, 45), (72, 45), (92, 43.6), (92, 47), (78, 50.6), (62, 51.6), (56, 49)), "ffb8c4", fat=4, low=DEEP, ink=1.2)
    s.flat(tape("M 95 43.4 C 82 45.6 68 46 60 42.6", 1.1, 1.4, .9), INK); [s.flat(pts((x - 1, 44.6), (x + 1, 44.6), (x, 46.8)), "ffffff") for x in (70, 74.6, 79.2, 83.8, 88.4)]; lids(s, eye(s, 57.6, 33, 3.6, (.5, .2), iris="3a78c8"), 57.6, 33, 3.6, "f58aa4", .30, 0, 6); s.put([smooth((88, 38.4), (82, 36), (76, 38.6), (69, 36), (66, 38.6), (72, 41), (80, 41.6))], BAND, fat=2, ink=.8)
    s.put(smooth((36, 49), (48, 53.6), (61, 51), (62, 55), (48, 58), (35.4, 53)), CHIEF, fat=3, ink=1.3); hat(s, 50, 16, 28, True)
    s.put(limb((48, 57), (47.4, 71), (49, 85), w=(14, 12.5, 11)), LINEN, fat=6, low=LSH); s.put(limb((48.8, 83.4), (49.2, 87.4), w=(12, 12)), "fffdf8", fat=2, ink=1.1); s.put(smooth((44, 88), (54, 87.6), (56, 94), (53, 100), (46, 100), (43.6, 95)), DOL, fat=4, low=DEEP, ink=1.3); [s.flat(tape(pts((46.6 + 2.6 * i, 95), (46.8 + 2.6 * i, 99.6)), .7), "a83a5e", .8) for i in range(3)]; s.put(limb((53, 89), (57, 92.6), (56.4, 96.4), w=(4, 3.8, 3)), DOL, fat=2, ink=1)
@view("bufeo", "back")
def _(s):
    [(trouser(s, 50 + 10 * k, k), shoe(s, 50 + 10 * k, k)) for k in (-1, 1)]; [sleeve(s, k) for k in (-1, 1)]; s.put(smooth((34, 50), (50, 46), (66, 50), (72, 66), (73, 84), (68, 95), (50, 93), (32, 95), (27, 84), (28, 66)), LINEN, fat=16, low=LSH); s.flat(tape("M 50 54 L 50 80", .7), "a890b0", .9)
    s.put(limb((50, 82), (50, 90), (50, 86), w=(15, 12, 9)), DOL, fat=6, low=DEEP); fluke(s, 50, 38); s.put(smooth((32, 40), (33, 27), (41, 20), (50, 18), (59, 20), (67, 27), (68, 40), (61, 50), (50, 53), (39, 50)), DOL, fat=15, low="f07a98"); s.put(smooth((36, 49), (50, 53), (64, 49), (65, 53.6), (50, 58), (35, 53.6)), CHIEF, fat=3, ink=1.3); hat(s, 50, 16, 29)
@view("bufeo", "rose")
def _(s):
    s.put(limb((50, 112), (48, 80), (50, 46), w=(2.6, 2.4, 2.2)), "2f9a48", fat=1.2, ink=1.2); [s.put(smooth(*q), "3fb85a", fat=3, ink=1.2, low="1c6a34") for q in (((48, 86), (34, 78), (27, 84), (38, 92)), ((49, 72), (62, 62), (70, 68), (60, 78)))]
    for r, c in ((20, "d81e3c"), (15, "f0405a"), (9.6, "ff6a7e"), (4.4, "ffa0a8")): s.put(smooth(*[(50 + r * (1 + .09 * np.sin(5 * a + r)) * np.cos(a), 34 + r * .92 * (1 + .09 * np.sin(5 * a + r)) * np.sin(a)) for a in np.linspace(0, 6.0, 16)]), c, fat=6, ink=1.4 if r > 18 else .7)

# ---------------------------------------------------------------- Monsieur Kapi, who does not exist: an okapi in a trench coat with the collar up. The stripes show where the coat ends
COAT_, KFUR, KLO, STR, MUZ, HOOF, CSH = "d8b078", "7a3a2a", "42201e", "f8f0e2", "f2dcc4", "2a1c28", "8a6238"
def hoofleg(s, x, k, side=False):
    m = s.put(smooth((x - 7, 88), (x + 7, 88), (x + 6.4 + k, 104), (x + 6 + k, 111), (x - 6 + k, 111), (x - 6.4 + k, 104)), KFUR, fat=5, low=KLO); [s.flat(tape(f"M {x - 9} {y} C {x - 3} {y - 2.2} {x + 4} {y - 2} {x + 9} {y + .4}", 2.5), STR, 1, m) for y in (94, 99, 104)]
    q = ((x - 7, 107), (x + 7, 107), (x + 11, 113), (x + 11.6, 118), (x - 8, 118)) if side else ((x - 6 + k, 107), (x + 6 + k, 107), (x + 8 + 1.6 * k, 118), (x - 8 + 1.6 * k, 118)); s.put(smooth(*q), HOOF, fat=4, shine=.8)
    if not side: s.flat(tape(pts((x + 1.6 * k, 110), (x + 1.6 * k, 118)), .9), "0c0a14")
def coatarm(s, k):
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(65), 58), (X(76), 71), (X(83), 85), w=(14, 12.5, 11.5)), COAT_, fat=6, low=CSH); s.put(limb((X(81.6), 81), (X(83.8), 87), w=(12.8, 13)), "c89a62", fat=2, ink=1.1)
    m = s.put(smooth((X(79.6), 87), (X(88), 85), (X(90.6), 92), (X(89), 99), (X(83.6), 100.4), (X(79.4), 95)), HOOF, fat=4, shine=.7, ink=1.3); s.flat(tape(pts((X(86), 93), (X(86.6), 100)), .9), "0c0a14", 1, m)
def ears(s, back=False):
    for k in (-1, 1):
        X = lambda x: 50 + k * (x - 50); s.put(smooth((X(60), 23), (X(70), 20), (X(83), 12), (X(85), 6), (X(75), 6), (X(60), 14)), KFUR, fat=5, low=KLO)
        if not back: s.flat(smooth((X(64), 19), (X(72), 16.4), (X(80), 10), (X(79), 8.4), (X(70), 11)), "e8a890", .9)
        s.put(limb((X(55), 13), (X(56.4), 4), w=(4.6, 4.2, 4)), KFUR, fat=2, ink=1.2, low=KLO); s.put(oval(X(56.6), 3.4, 2.8), "f0d8b0", fat=2, ink=1)
def coatbody(s): return s.put(smooth((36, 56), (50, 52), (64, 56), (71, 72), (74, 88), (76, 96), (50, 99), (24, 96), (26, 88), (29, 72)), COAT_, fat=15, low=CSH)
@view("kapi", "front")
def _(s):
    [hoofleg(s, 50 + 10 * k, k) for k in (-1, 1)]; ears(s); [coatarm(s, k) for k in (-1, 1)]; s.put(limb((50, 58), (50, 46), w=(16, 15, 15)), KFUR, fat=6, low=KLO); coatbody(s); s.put(smooth((42, 54), (58, 54), (50, 68)), KFUR, fat=3, low=KLO, ink=1); s.flat(tape("M 50 68 L 50 97", .9), "6a4628", .8)
    s.put(smooth((27, 77), (50, 80), (73, 77), (74, 82), (50, 85.4), (26, 82)), "9a6a3a", fat=2.4, ink=1.1); s.put(box(45, 77.6, 55, 86.4, 1.4), GOLD, cut=box(47.4, 80, 52.6, 84, .6), fat=1.4, ink=1); [s.put(oval(x, y, 1.6), "6a3a20", fat=1.2, ink=.7) for x in (43, 57) for y in (72, 91)]
    [s.put(smooth((50 + k * 14, 58), (50 + k * 19, 46), (50 + k * 14, 41.6), (50 + k * 8, 50), (50 + k * 1.4, 64), (50 + k * 5, 71)), "e8c48c", fat=3, ink=1.2, low="a87a48") for k in (-1, 1)]
    s.put(smooth((36, 24), (39, 14), (50, 10), (61, 14), (64, 24), (61, 36), (56, 45), (44, 45), (39, 36)), KFUR, fat=11, low="5a2a24"); s.put(smooth((41, 34), (50, 30), (59, 34), (60, 44), (56, 50.6), (50, 52), (44, 50.6), (40, 44)), MUZ, fat=8, low="c89a84"); s.put(smooth((43.4, 38), (50, 35.6), (56.6, 38), (55, 43.4), (50, 45), (45, 43.4)), "5a3438", fat=4, ink=.9, shine=.6); [s.flat(oval(x, 40, 1.3, .9), "1c0c14") for x in (47, 53)]; s.flat(tape("M 44 47.4 C 47 49.6 53 49.6 57 46.4", .8, 1.2, .6), "3a1c22")
    [s.put(smooth((50 + k * 3, 22), (50 + k * 13, 20.6), (50 + k * 14.4, 26), (50 + k * 10.6, 31), (50 + k * 4.6, 30.4), (50 + k * 2.4, 26)), "1c2036", fat=4, shine=1) for k in (-1, 1)]; s.flat(tape("M 47 23.6 L 53 23.6", 1.8), "1c2036"); [s.flat(tape(pts((x, 22.6), (x + 3.4, 27)), 1.2), "a8c8ff", .8) for x in (39.6, 56)]
@view("kapi", "side")
def _(s):
    s.put(limb((36, 84), (29, 92), (28, 99), w=(3.4, 3, 2.4)), KFUR, fat=1.6, low=KLO); s.put(smooth((25.6, 97), (30.6, 97), (31, 104), (28, 107), (25, 104)), KLO, fat=2); hoofleg(s, 49, 0, True)
    s.put(smooth((46, 9), (39, 8), (33, 3), (31, 8), (36, 15), (45, 19)), KFUR, fat=4, low=KLO); s.put(limb((52, 13), (50, 4), w=(4.6, 4.2, 4)), KFUR, fat=2, ink=1.2, low=KLO); s.put(oval(49.8, 3.4, 2.8), "f0d8b0", fat=2, ink=1)
    s.put(limb((47, 60), (51, 46), (53, 36), w=(19, 15, 15)), KFUR, fat=6, low=KLO); s.put(smooth((36, 56), (48, 52), (59, 56), (66, 72), (67, 88), (68, 96), (48, 98.6), (29, 97), (31, 86), (32, 70)), COAT_, fat=15, low=CSH); s.put(smooth((31.4, 77), (48, 80), (66.6, 77), (67.6, 82), (48, 85.2), (30.8, 82)), "9a6a3a", fat=2.4, ink=1.1); s.put(smooth((36, 60), (36, 47), (44, 43), (55, 47), (63, 58), (64, 68), (56, 62), (46, 58)), "e8c48c", fat=3, ink=1.2, low="a87a48")
    s.put(smooth((42, 26), (45, 14), (55, 9), (66, 13), (72, 24), (68, 36), (58, 44), (47, 42), (42, 35)), KFUR, fat=11, low="5a2a24"); s.put(smooth((64, 25), (74, 28), (86, 33), (90, 39), (87, 46.6), (78, 48), (66, 46), (60, 40)), MUZ, fat=8, low="c89a84"); s.put(smooth((81, 31), (88, 32.6), (92, 38), (89, 42.6), (83, 40)), "5a3438", fat=4, ink=.9, shine=.6); s.flat(oval(88, 37, 1.3, 1), "1c0c14"); s.flat(tape("M 88 44.4 C 81 45.6 73 44 67 40", .7, 1.2, .5), "3a1c22")
    s.put(smooth((60, 20), (69, 19.4), (74, 24), (72, 30), (64, 30.4), (59, 26)), "1c2036", fat=4, shine=1); s.flat(tape("M 60 22 L 46 20.6", 1.8), "1c2036"); s.flat(tape(pts((63, 21.6), (67, 26.6)), 1.2), "a8c8ff", .8)
    s.put(limb((47, 58), (46, 71), (48, 84), w=(14, 12.5, 11.5)), COAT_, fat=6, low=CSH); s.put(limb((47.6, 80.6), (48.4, 87), w=(12.8, 13)), "c89a62", fat=2, ink=1.1); m = s.put(smooth((43.4, 87.4), (54, 87), (55.6, 94), (52, 100.4), (46, 100.4), (43, 95)), HOOF, fat=4, shine=.7, ink=1.3); s.flat(tape(pts((50, 92), (50.4, 100.4)), .9), "0c0a14", 1, m)
@view("kapi", "back")
def _(s):
    [hoofleg(s, 50 + 10 * k, k) for k in (-1, 1)]; ears(s, True); [coatarm(s, k) for k in (-1, 1)]; s.put(smooth((36, 24), (39, 14), (50, 10), (61, 14), (64, 24), (62, 36), (57, 44), (43, 44), (38, 36)), KFUR, fat=11, low="5a2a24"); s.put(limb((50, 58), (50, 42), w=(16, 15, 15)), KFUR, fat=6, low=KLO); coatbody(s)
    s.put(smooth((36, 58), (38, 46), (50, 43.6), (62, 46), (64, 58), (50, 62)), "e8c48c", fat=3, ink=1.2, low="a87a48"); s.put(smooth((30, 64), (50, 60), (70, 64), (70, 71), (50, 74), (30, 71)), "e0ba84", fat=3, ink=1.1, low="a87a48"); s.put(smooth((27, 77), (50, 80), (73, 77), (74, 82), (50, 85.4), (26, 82)), "9a6a3a", fat=2.4, ink=1.1); s.flat(tape("M 50 86 L 50 98", 1), "6a4628", .9); s.put(limb((50, 86), (52, 93), (51, 99), w=(3.4, 3, 2.4)), KFUR, fat=1.6, low=KLO); s.put(smooth((48.4, 97), (53.6, 97), (54, 104), (51, 107), (48, 104)), KLO, fat=2)
@view("kapi", "paper")
def _(s):
    s.put(box(12, 36, 88, 92, 1), "fffaf0", fat=3, low="d8d0d0"); s.flat(tape("M 50 36 L 50 92", .8), "b8b0b8"); s.flat(box(17, 41, 83, 49, 0), "2a2438"); [s.flat(box(a, y, a + 28, y + 2, 0), "8a8498") for y in (72, 77, 82, 87) for a in (18, 54)]; s.put([oval(33, 60, 7), oval(67, 60, 7)], "6a9ad8", fat=2, ink=1.1, shine=0)

# ---------------------------------------------------------------- Lorita: a scarlet macaw in a market apron. Her wings are her arms: red, then yellow, then blue, the last feathers are fingers
MAC, MLO, MYE, MBL, APR, ALO, BEAK, BLO, CLAW, FACE = "f0342e", "a01428", "ffc82e", "2f6ae0", "3fc0a0", "1a7a74", "fff0d4", "e0b888", "4a4658", "fff6ea"
def crest(s, x, y, k=1.0): s.put([limb((x - 1, y + 2), (x + 3 * k, y - 8), (x + 11 * k, y - 11), w=(5, 4.4, 2)), limb((x + 1, y + 3), (x + 9 * k, y - 4), (x + 17 * k, y - 4), w=(5, 4.4, 2)), limb((x + 2, y + 6), (x + 11 * k, y + 2), (x + 18 * k, y + 5), w=(5, 4.4, 2))], MAC, fat=2.4, ink=1.3, low=MLO)
def bird_leg(s, x, side=False):
    s.put(limb((x, 94), (x, 111), w=(6.4, 5)), CLAW, fat=2.4); toes = ((9, 1.4), (6.4, 3.4), (-6, 1.4)) if side else ((-7, 1.6), (0, 3.4), (7, 1.6)); s.put([limb((x, 111.6), (x + d * .6, 113), (x + d, 114.4 + e * .6), w=(5.4, 5, 3)) for d, e in toes], CLAW, fat=2, ink=1.2)
def wing(s, k):
    X = lambda x: 50 + k * (x - 50); s.put([limb((X(80), 80), (X(85), 90), (X(86) , 100), w=(7, 6.4, 3)), limb((X(83), 79), (X(91), 88), (X(95), 97), w=(7, 6.4, 3))], MBL, fat=3, ink=1.2, low="183a8a"); s.put([limb((X(76), 78), (X(79), 88), (X(77.6), 97), w=(7, 6, 3))], MBL, fat=3, ink=1.2, low="183a8a")
    s.put(smooth((X(69), 68), (X(80), 64), (X(90), 80), (X(87), 86), (X(80), 85), (X(73), 82)), MYE, fat=4, ink=1.2, low="d08a18"); s.put(smooth((X(60), 55), (X(68), 53), (X(78), 62), (X(84), 74), (X(78), 78), (X(70), 74), (X(63), 66)), MAC, fat=7, low=MLO)
def torso(s, side=False): return s.put(smooth((36, 58), (48, 52), (61, 57), (69, 72), (68, 88), (58, 97), (44, 97), (34, 90), (31, 74)) if side else smooth((34, 57), (50, 52), (66, 57), (73, 74), (70, 90), (60, 98), (40, 98), (30, 90), (27, 74)), MAC, fat=17, low=MLO)
def dots(s, a, P): [s.flat(oval(x, y, 1.9), "fff4c0", .85, a) for x, y in P]
def tails(s, x, side=False):
    for d, c, lo in (((-5, 0), MYE, "d08a18"), ((5, 0), MBL, "183a8a"), ((0, 0), MAC, MLO)) if not side else (((-7, 1), MBL, "183a8a"), ((-3, 2), MYE, "d08a18"), ((0, 0), MAC, MLO)): s.put(limb((x + d[0] * .3, 88), (x + d[0] * (.7 if not side else 1.3) - (9 if side else 0), 102), (x + d[0] * (1 if not side else 1.6) - (15 if side else 0), 113 - 2 * d[1]), w=(9, 8, 4)), c, fat=3, ink=1.3, low=lo)
@view("lorita", "front")
def _(s):
    tails(s, 50); [bird_leg(s, 50 + 9.6 * k) for k in (-1, 1)]; [wing(s, k) for k in (-1, 1)]; torso(s)
    a = s.put(smooth((37, 66), (50, 68), (63, 66), (70, 80), (66, 97), (50, 101), (34, 97), (30, 80)), APR, fat=5, low=ALO, ink=1.2); dots(s, a, ((38, 72), (50, 72), (62, 72), (34, 84), (66, 84), (39, 95), (61, 95))); s.put(smooth((40, 79), (50, 81), (60, 79), (59, 91), (50, 94), (41, 91)), "2aa088", fat=2, ink=.9); [s.put(oval(x, y, 2.6), GOLD, fat=1.6, ink=.8) for x, y in ((45, 79.6), (50, 78.4), (55, 79.6))]; s.put([limb((38, 67), (40, 58), w=(2.6, 2.6)), limb((62, 67), (60, 58), w=(2.6, 2.6))], ALO, fat=1, ink=.9)
    crest(s, 50, 16); s.put(smooth((29, 38), (33, 22), (50, 13), (67, 22), (71, 38), (64, 52), (50, 57), (36, 52)), MAC, fat=15, low="c01c28"); [s.put(smooth((50 + k * 6, 30), (50 + k * 14, 26), (50 + k * 19, 33), (50 + k * 17, 43), (50 + k * 10, 47), (50 + k * 6, 42)), FACE, fat=5, low="ecc8c0", ink=1) for k in (-1, 1)]
    for x, t in ((37.6, 14), (62.4, -14)): lids(s, eye(s, x, 34.4, 4.2, (0, .1), iris="ffb81e"), x, 34.4, 4.2, "f4c8b8", .24, 0, t)
    s.put([tape("M 31 28.4 C 35 24.6 40 25 44 28.6", 1, 2.4, .8), tape("M 69 28.4 C 65 24.6 60 25 56 28.6", 1, 2.4, .8)], "7a1024", fat=1, ink=.4); s.put(smooth((44, 50), (50, 48), (56, 50), (55, 57), (50, 59), (45, 57)), "2a2438", fat=3, shine=.7); s.put(smooth((41, 33), (50, 27), (59, 33), (59, 42), (55, 50), (51, 58), (49, 58), (45, 50), (41, 42)), BEAK, fat=8, low=BLO, shine=.6); [s.flat(oval(x, 35, 1.3, .9), "6a4030") for x in (46, 54)]
@view("lorita", "side")
def _(s):
    tails(s, 38, True); bird_leg(s, 50, True); torso(s, True); a = s.put(smooth((57, 64), (64, 66), (71, 80), (70, 95), (60, 100), (46, 99), (42, 94), (54, 84)), APR, fat=5, low=ALO, ink=1.2); dots(s, a, ((61, 72), (66, 80), (58, 87), (65, 93), (50, 96))); s.put(limb((58, 66), (48, 60), w=(2.6, 2.6)), ALO, fat=1, ink=.9)
    crest(s, 46, 18, -.9); s.put(smooth((31, 38), (35, 22), (49, 13), (62, 18), (68, 30), (66, 46), (54, 56), (40, 53)), MAC, fat=15, low="c01c28"); s.put(smooth((52, 30), (60, 26), (67, 32), (67, 43), (60, 48), (52, 43)), FACE, fat=5, low="ecc8c0", ink=1); lids(s, eye(s, 58.6, 34.4, 4.2, (.5, .1), iris="ffb81e"), 58.6, 34.4, 4.2, "f4c8b8", .24, 0, -8); s.put(tape("M 53 27.6 C 57 23.8 63 24.4 66 28", 1, 2.4, .8), "7a1024", fat=1, ink=.4)
    [s.flat(tape(d, .3, .9, .3), "e0606a", .9) for d in ("M 56 41 C 59 42.4 62 42 65 40", "M 57 44 C 60 45.4 62 45 64 43.6")]; s.put(smooth((65, 46), (70, 47), (78, 51), (79, 56), (73, 58.4), (66, 54)), "2a2438", fat=4, shine=.7); s.put(smooth((64, 31), (74, 27), (86, 32), (92, 43), (90, 55), (87, 58), (84, 50), (76, 46), (66, 47)), BEAK, fat=8, low=BLO, shine=.6); s.flat(oval(70, 32.6, 1.5, 1), "6a4030")
    s.put([limb((47, 80), (45, 91), (46, 101), w=(7, 6.4, 3)), limb((51, 80), (53, 91), (55, 100), w=(7, 6.4, 3))], MBL, fat=3, ink=1.2, low="183a8a"); s.put(smooth((42, 70), (54, 68), (57, 82), (52, 88), (45, 88), (41, 82)), MYE, fat=4, ink=1.2, low="d08a18"); s.put(smooth((41, 60), (49, 56), (56, 62), (57, 74), (50, 80), (42, 76), (39, 68)), MAC, fat=7, low=MLO)
@view("lorita", "back")
def _(s):
    [bird_leg(s, 50 + 9.6 * k) for k in (-1, 1)]; crest(s, 50, 16, -1); [wing(s, k) for k in (-1, 1)]; torso(s); tails(s, 50); s.put([smooth((44, 84), (50, 82), (56, 84), (55, 88), (45, 88)), smooth((49, 85), (40, 80), (39, 89)), smooth((51, 85), (60, 80), (61, 89)), smooth((49, 87), (45, 97), (49, 98)), smooth((51, 87), (55, 97), (51, 98))], APR, fat=2.4, ink=1.1, low=ALO)
    s.put(smooth((29, 38), (33, 22), (50, 13), (67, 22), (71, 38), (64, 52), (50, 57), (36, 52)), MAC, fat=15, low="c01c28")
@view("lorita", "fan")
def _(s):
    m = s.put(smooth((50, 18), (74, 30), (80, 56), (62, 74), (50, 78), (38, 74), (20, 56), (26, 30)), "e8c878", fat=6, low="b08a3a"); [s.flat(tape(pts((x, 10), (x + 26 * d, 84)), 1.5), "c09a48", .75, m) for x in range(0, 101, 8) for d in (1, -1)]; s.put(limb((50, 74), (50, 104), w=(7, 6.4)), "a87a3a", fat=2.6); s.put([box(45, 78, 55, 81.6, 1), box(45, 84, 55, 87.6, 1)], "d8342e", fat=1.6, ink=1)

# ---------------------------------------------------------------- Don Eusebio: a man who wears his house. Iron walls for a body, a balcony for a belt, the roof on four posts over his head
IRON, IRLO, RUSTY, SHUT, SHLO, TILE, TILO, BOOT, BOLO, RAIL, ESK, ESLO, STEEL = "aab8c8", "66748e", "d0713a", "3f9a7a", "1f6a5a", "e2733a", "a03c22", "e8b22a", "b0741a", "4a5672", "c4825a", "9a5a3c", "d4dcec"
def rivets(s, P): [s.put(oval(x, y, .95), "e4ecf4", fat=1, ink=.35, drop=False) for x, y in P]
def boot(s, x, side=False):
    s.put(limb((x, 90), (x, 104), w=(9, 8)), "4a5a86", fat=4); s.put(smooth((x - 6, 100), (x + 6, 100), (x + 6.4, 107), (x + 13, 110), (x + 13.6, 116), (x - 6.4, 116), (x - 6.6, 108)) if side else smooth((x - 6, 100), (x + 6, 100), (x + 7, 109), (x + 7.4, 116), (x - 7.4, 116), (x - 7, 109)), BOOT, fat=6, low=BOLO, shine=.7)
def balcony(s, x0, x1, pots):
    s.put(box(x0, 82, x1, 85.4, 1), RAIL, fat=2, ink=1.2); [s.put(tape(f"M {x} 84 C {x - 1.6} 88 {x + 1.6} 89 {x} 94", 1.5), RAIL, fat=1, ink=.8, drop=False) for x in np.arange(x0 + 3, x1 - 1, 5.6)]; s.put(box(x0 - 1, 93, x1 + 1, 96.4, 1), RAIL, fat=2, ink=1.2); [s.put(oval(x, 81, 3.3, 2.7), c, fat=2, ink=.9) for x, c in pots]
def sleeve(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(78), 55), (X(89), 64), (X(92), 78), w=(13, 12, 9.4)), IRON, fat=5, low=IRLO); rivets(s, [(X(x), y) for x, y in ((81.4, 57.4), (88.4, 64.4), (91, 72))]); s.put(limb((X(92), 80), (X(92.6), 87), w=(9, 7)), ESK, fat=4, low=ESLO); s.put(limb((X(89), 82), (X(87.6), 87), w=(4, 3.2)), ESK, fat=2, ink=1.1, low=ESLO)
def posts(s, X): [s.put(tape(pts((x, 22), (x, 50)), 2.6), RAIL, fat=1.4, ink=1.1) for x in X]
@view("eusebio", "front")
def _(s):
    [boot(s, x) for x in (39, 61)]; posts(s, (25, 75)); [sleeve(s, k) for k in (-1, 1)]; s.put(pts((21, 48), (79, 48), (81, 92), (19, 92)), IRON, fat=4, low=IRLO, shine=.5); [s.flat(tape(pts(a, b), 1), "3c4660", .8) for a, b in (((20.4, 60), (79.6, 60)), ((19.8, 77), (80.2, 77)), ((37, 48), (36, 92)), ((63, 48), (64, 92)))]; rivets(s, [(x, y) for y in (51, 57, 63, 74, 80) for x in (24, 34, 40, 60, 66, 76)]); s.flat([smooth((21, 82), (29, 80), (32, 87), (26, 91), (20, 91)), smooth((68, 49), (77, 49), (78, 56), (72, 59))], RUSTY, .55)
    s.put(box(39, 61.5, 61, 79, 1), "2a3452", ink=1.2, fat=2, drop=False); s.flat(box(41.4, 64, 58.6, 77, .5), "ffe08a"); s.flat([box(49.3, 64, 50.7, 77, 0), box(41, 69.6, 59, 71, 0)], "2a3452"); [s.put(q, SHUT, fat=2, ink=1.1, low=SHLO) for q in (pts((30, 60.4), (38.6, 61.8), (38.6, 79), (29.4, 80.4)), pts((70, 60.4), (61.4, 61.8), (61.4, 79), (70.6, 80.4)))]; [s.flat(tape(pts((q, y), (b, y)), .8), "1a5046", .9) for q, b in ((31, 37), (63, 69)) for y in (65, 68.4, 71.8, 75.2)]; balcony(s, 17, 83, ((24, "ff6a8a"), (30, "ffd24a"), (71, "ff6a8a"), (77, "ffffff")))
    s.put(smooth((37, 32), (38, 22), (50, 17), (62, 22), (63, 33), (60, 46), (50, 51), (40, 46)), ESK, fat=9, low=ESLO); [s.put(oval(x, 33, 3.2, 4.6), ESK, fat=2, ink=1.2) for x in (35.6, 64.4)]; [lids(s, eye(s, x, 30.4, 3.2, (0, .1)), x, 30.4, 3.2, "b0704a", .28, .12, t) for x, t in ((44.2, 8), (55.8, -8))]; [s.put(limb((50 + k * 2.6, 25.6), (50 + k * 6.4, 23.6), (50 + k * 11, 26), w=(1.8, 3.2, 1.8)), "f4f0ea", fat=1.4, ink=.8, drop=False) for k in (-1, 1)]; s.put(smooth((47.4, 29), (52.6, 29), (55, 36), (50, 38.6), (45, 36)), "d08a62", fat=3, ink=.9, drop=False)
    s.put(smooth((50, 37), (57, 36.6), (65, 42), (68, 48.6), (59, 46.4), (50, 42.4), (41, 46.4), (32, 48.6), (35, 42), (43, 36.6)), "fdf8f0", fat=4, ink=1.2, low="d4ccd4")
    s.put(pts((50, 2), (87, 22), (83.4, 27), (50, 10), (16.6, 27), (13, 22)), TILE, fat=4, low=TILO, shine=.5); [s.flat(tape(pts((50 + k * x, 3.6 + .54 * x), (50 + k * x, 9.2 + .50 * x)), .9), "7a2a1a", .8) for x in (6, 12, 18, 24, 30) for k in (-1, 1)]; s.put(box(63, 1, 70, 14, .6), "c05a3a", fat=2, ink=1.2); s.put(box(61.6, -1, 71.4, 3, .6), "e8ecf4", fat=1.4, ink=1)
@view("eusebio", "side")
def _(s):
    boot(s, 48, True); posts(s, (31, 69)); s.put(pts((29, 48), (71, 48), (73, 92), (27, 92)), IRON, fat=4, low=IRLO, shine=.5); [s.flat(tape(pts(a, b), 1), "3c4660", .8) for a, b in (((28.4, 60), (71.6, 60)), ((27.6, 77), (72.4, 77)))]; rivets(s, [(x, y) for y in (51, 57, 63, 74, 80) for x in (32, 68)]); s.flat(smooth((28, 82), (36, 80), (39, 88), (32, 91), (27, 91)), RUSTY, .55); balcony(s, 25, 77, ((31, "ffd24a"), (71, "ff6a8a")))
    s.put(smooth((37, 34), (38, 22), (49, 17), (60, 21), (63, 32), (61, 44), (52, 51), (41, 47)), ESK, fat=9, low=ESLO); s.put(oval(46.6, 34, 3.4, 4.8), ESK, fat=2, ink=1.2, low=ESLO); lids(s, eye(s, 57.6, 30.4, 3.0, (.5, .1)), 57.6, 30.4, 3.0, "b0704a", .28, .12, -6); s.put(limb((54, 25), (58, 23.4), (62.4, 25.6), w=(1.8, 3.2, 1.8)), "f4f0ea", fat=1.4, ink=.8, drop=False); s.put(smooth((61, 29), (65, 31), (68.6, 35.6), (66, 38.6), (61, 37.6)), "d08a62", fat=3, ink=.9); s.put(smooth((66, 38), (70, 41), (69, 46.6), (60, 47), (52, 49.4), (54, 42), (60, 38)), "fdf8f0", fat=4, ink=1.2, low="d4ccd4")
    s.put(limb((48, 55), (47, 66), (50, 79), w=(13, 12, 9.4)), IRON, fat=5, low=IRLO); rivets(s, ((48, 57), (47, 66), (49, 74))); s.put(limb((50, 81), (51, 88), w=(9, 7)), ESK, fat=4, low=ESLO); s.put(limb((53.6, 82), (55, 87), w=(4, 3.2)), ESK, fat=2, ink=1.1, low=ESLO)
    s.put(box(46, 1, 53, 14, .6), "c05a3a", fat=2, ink=1.2); s.put(box(44.6, -1, 54.4, 3, .6), "e8ecf4", fat=1.4, ink=1); s.put(pts((24, 3), (76, 3), (78, 26), (22, 26)), TILE, fat=4, low=TILO, shine=.5); [s.flat(tape(f"M 23 {y} L 77 {y}", .9), "7a2a1a", .8) for y in (9, 15, 21)]
@view("eusebio", "back")
def _(s):
    [boot(s, x) for x in (39, 61)]; posts(s, (25, 75)); s.put(smooth((37, 32), (38, 22), (50, 17), (62, 22), (63, 33), (60, 46), (50, 51), (40, 46)), ESK, fat=9, low=ESLO); [s.put(oval(x, 33, 3.2, 4.6), ESK, fat=2, ink=1.2) for x in (35.6, 64.4)]; s.put(limb((38, 41), (50, 45), (62, 41), w=(4, 5, 4)), "f4f0ea", fat=2, ink=1); [sleeve(s, k) for k in (-1, 1)]
    s.put(pts((21, 48), (79, 48), (81, 92), (19, 92)), IRON, fat=4, low=IRLO, shine=.5); [s.flat(tape(pts(a, b), 1), "3c4660", .8) for a, b in (((20.4, 60), (79.6, 60)), ((19.8, 77), (80.2, 77)), ((37, 48), (36, 92)), ((63, 48), (64, 92)))]; rivets(s, [(x, y) for y in (51, 57, 63, 74, 80) for x in (24, 34, 40, 60, 66, 76)]); s.put(box(40, 62, 60, 92, .6), "2a3452", fat=2, ink=1.3); balcony(s, 17, 83, ((24, "ffffff"), (76, "ff6a8a")))
    s.put(pts((50, 2), (87, 22), (83.4, 27), (50, 10), (16.6, 27), (13, 22)), TILE, fat=4, low=TILO, shine=.5); [s.flat(tape(pts((50 + k * x, 3.6 + .54 * x), (50 + k * x, 9.2 + .50 * x)), .9), "7a2a1a", .8) for x in (6, 12, 18, 24, 30) for k in (-1, 1)]; s.put(box(30, 1, 37, 14, .6), "c05a3a", fat=2, ink=1.2); s.put(box(28.6, -1, 38.4, 3, .6), "e8ecf4", fat=1.4, ink=1)
@view("eusebio", "door")
def _(s): s.put(box(28, 14, 72, 108, 1), SHUT, fat=5, low=SHLO); [s.put(box(34, y0, 66, y1, 1), "38b48e", fat=2.4, ink=1) for y0, y1 in ((20, 56), (64, 102))]; s.put(oval(50, 38, 11), "fffaf0", fat=3, ink=1); s.flat(pts((46, 35), (50.4, 30.4), (53, 30.4), (53, 44), (55.6, 44), (55.6, 46.6), (46, 46.6), (46, 44), (49, 44), (49, 36), (46.6, 37.6)), "1c2a4a"); s.put(oval(33, 60, 3), GOLD, fat=2.4, ink=1)
@view("eusebio", "spanner")
def _(s): s.put(limb((50, 116), (50, 70), (50, 34), w=(8, 7, 7.4)), STEEL, fat=3.4, low="8896b4"); s.put(smooth((36, 32), (31, 18), (37, 6), (41.6, 9), (40, 19), (46, 24), (54, 24), (60, 19), (58.4, 9), (63, 6), (69, 18), (64, 32), (50, 39)), STEEL, fat=5, low="8896b4", shine=.8)

# ---------------------------------------------------------------- Captain Casimiro: asleep since 1998, in uniform, barefoot, with a life belt round his belly and the hammock on his back
CSK, CLO, NAVY_, NALO, LINEN, LILO, BEARD_, BELO, CAPW, CAPL, HAMM, HALO, RING_ = "b0764e", "7a4a34", "2f4a8c", "16224e", "fff4e4", "c0b4cc", "6a6a80", "3e3e58", "fffaf0", "ccc4dc", "ffd24a", "e07a2a", "f0442e"
def bare_foot(s, x, side=False):
    s.put(limb((x, 92), (x, 107), w=(16, 13.4)), LINEN, fat=6, low=LILO); s.put(smooth((x - 7, 107), (x + 6, 106), (x + 15, 111), (x + 16, 115.6), (x - 7, 116), (x - 8.6, 112)) if side else smooth((x - 7, 107), (x + 7, 107), (x + 9, 113), (x + 7, 116), (x - 7, 116), (x - 9, 113)), CSK, fat=4, low=CLO)
    if not side: [s.flat(tape(pts((x + d, 112.6), (x + d, 116)), .7), CLO, .8) for d in (-5, -2, 1, 4)]
def cuffed(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(71), 58), (X(84), 68), (X(88), 82), w=(14, 13, 10)), NAVY_, fat=6, low=NALO); [s.put(limb((X(83.6), y + .4), (X(92.4), y - 1.4), w=(1.4, 1.4)), GOLD, fat=.8, ink=.5) for y in (78, 81)]; s.put(limb((X(88.6), 86), (X(89.4), 93), w=(9.4, 7)), CSK, fat=4, low=CLO); s.put(limb((X(85.4), 87), (X(84), 92), w=(4, 3.2)), CSK, fat=2, ink=1.1, low=CLO)
def captains_cap(s, x, w, peak=None):
    if peak == "front": s.put(smooth((x - 22, 30), (x - 18, 25), (x, 21), (x + 18, 25), (x + 22, 30), (x + 12, 32), (x, 31), (x - 12, 32)), "1c2444", fat=3, shine=.9)
    if peak == "side": s.put(smooth((x + 10, 24), (x + 22, 25), (x + 29, 30.6), (x + 26, 32.4), (x + 10, 29.6)), "1c2444", fat=3, shine=.9)
    s.put(smooth((x - w, 25), (x - w - 4, 13), (x - w * .66, 6), (x, 3.6), (x + w * .66, 6), (x + w + 4, 13), (x + w, 25), (x, 27)), CAPW, fat=8, low=CAPL); s.put(smooth((x - w, 27), (x - w - .4, 21), (x, 17), (x + w + .4, 21), (x + w, 27), (x, 24.6)), NAVY_, fat=2.4, ink=1)
def lifebelt(s, w): m = s.put(np.vstack([oval(50, 84, w, 13, 0, 0, 180), oval(50, 78, w - 4, 6, 0, 180, 0)]), CAPW, fat=6, low="d0c4d0"); [s.flat(turn(box(-6, -16, 6, 16, 0), d, (0, 0), 1, q), RING_, .97, m) for d, q in ((52, (50 - w * .82, 87)), (0, (50, 91)), (-52, (50 + w * .82, 87)))]
@view("casimiro", "front")
def _(s):
    [bare_foot(s, x) for x in (39, 61)]; [cuffed(s, k) for k in (-1, 1)]; s.put(smooth((32, 52), (50, 47), (68, 52), (78, 70), (74, 90), (62, 99), (38, 99), (26, 90), (22, 70)), NAVY_, fat=18, low=NALO); s.put(smooth((42, 50), (58, 50), (60, 72), (56, 97), (44, 97), (40, 72)), "fff6ea", fat=9, low="d0c0c8", ink=1.1, drop=False); s.flat(oval(50, 65, .9), "8a7a90"); [s.put(oval(x, y, 1.6), GOLD, fat=1.2, ink=.8, drop=False) for x, y in ((37, 62), (63, 62), (36, 69), (64, 69))]; lifebelt(s, 34)
    s.put(smooth((33, 34), (36, 22), (50, 17), (64, 22), (67, 34), (63, 47), (50, 53), (37, 47)), CSK, fat=11, low="8e5638"); [s.put(oval(x, 35.6, 3.4, 4.6), CSK, fat=2, ink=1.1) for x in (32, 68)]; s.put(smooth((34, 37), (39, 41), (50, 42), (61, 41), (66, 37), (66, 47), (59, 55), (50, 58), (41, 55), (34, 47)), BEARD_, fat=7, low=BELO, ink=1.1); [s.flat(tape(d, .3, .8, .3), "a8a8bc", .8, s.last) for d in ("M 40 46 L 42 53", "M 46 49 L 47 56", "M 54 49 L 53 56", "M 60 46 L 58 53")]
    [s.flat(tape(d, .8, 1.5, .8), "2a1420") for d in ("M 38.6 33.6 C 41 36.2 45 36.2 47 34", "M 53 34 C 55 36.2 59 36.2 61.4 33.6")]; s.put(smooth((46.6, 33.6), (53.4, 33.6), (56, 39.6), (50, 42.6), (44, 39.6)), "c48660", fat=4, ink=.9, drop=False); s.put(oval(50, 47.6, 3.2, 3.4), "4a1420", fat=1.4, ink=.9, shine=0, drop=False); captains_cap(s, 50, 20, "front"); s.put(star(50, 15.6, 5, 2.4, 6), GOLD, fat=2, ink=1, shine=.8)
@view("casimiro", "side")
def _(s):
    s.put(smooth((24, 48), (33, 46), (36, 60), (35, 84), (28, 94), (20, 86), (17, 66)), HAMM, fat=8, low=HALO); [s.flat(tape(d, 2.4), c, .95, s.last) for d, c in (("M 24 48 C 20 62 22 80 28 94", RING_), ("M 30 47 C 27 62 28 78 32 90", "2fa89a"))]; bare_foot(s, 48, True)
    s.put(smooth((38, 52), (50, 47), (61, 53), (73, 70), (72, 88), (62, 99), (42, 99), (32, 90), (30, 70)), NAVY_, fat=18, low=NALO); s.put(smooth((62, 54), (68, 60), (74, 72), (72, 88), (66, 96), (66, 74)), "fff6ea", fat=5, low="d0c0c8", ink=1.1, drop=False); lifebelt(s, 31)
    s.put(smooth((34, 34), (37, 22), (50, 17), (62, 22), (66, 34), (62, 47), (51, 53), (39, 48)), CSK, fat=11, low="8e5638"); s.put(smooth((47, 34), (52, 41), (60, 42), (67, 42), (69, 49), (62, 56), (52, 57), (44, 50), (43, 38)), BEARD_, fat=7, low=BELO, ink=1.1); s.put(oval(46, 35.6, 3.6, 4.8), CSK, fat=2, ink=1.1, low=CLO); s.flat(tape("M 56 34 C 58 36.4 61 36.2 63.4 34", .8, 1.5, .8), "2a1420"); s.put(smooth((64, 34), (69, 35), (72.6, 39.4), (69, 43), (63.6, 41.6)), "c48660", fat=4, ink=.9); s.put(oval(67, 47.4, 2.4, 2.8), "4a1420", fat=1.4, ink=.9, shine=0, drop=False); captains_cap(s, 49, 17, "side")
    s.put(limb((47, 58), (45, 69), (49, 82), w=(14, 13, 10)), NAVY_, fat=6, low=NALO); [s.put(limb((44.4, y), (53.6, y - 1), w=(1.4, 1.4)), GOLD, fat=.8, ink=.5) for y in (78.6, 81.6)]; s.put(limb((50, 86), (51, 93), w=(9.4, 7)), CSK, fat=4, low=CLO); s.put(limb((54, 87), (55.4, 92), w=(4, 3.2)), CSK, fat=2, ink=1.1, low=CLO)
@view("casimiro", "back")
def _(s):
    [bare_foot(s, x) for x in (39, 61)]; [cuffed(s, k) for k in (-1, 1)]; s.put(smooth((32, 52), (50, 47), (68, 52), (78, 70), (74, 90), (62, 99), (38, 99), (26, 90), (22, 70)), NAVY_, fat=18, low=NALO); lifebelt(s, 34); s.put(smooth((33, 34), (36, 22), (50, 17), (64, 22), (67, 34), (63, 47), (50, 53), (37, 47)), CSK, fat=11, low="8e5638"); s.put(smooth((34, 30), (50, 32), (66, 30), (66, 40), (60, 48), (50, 50), (40, 48), (34, 40)), BEARD_, fat=6, low=BELO, ink=1.1); [s.put(oval(x, 35.6, 3.4, 4.6), CSK, fat=2, ink=1.1) for x in (32, 68)]; captains_cap(s, 50, 20)
    h = s.put(smooth((66, 48), (74, 52), (71, 68), (56, 84), (38, 92), (28, 90), (30, 80), (46, 66), (56, 52)), HAMM, fat=8, low=HALO); [s.flat(tape(d, 2.6), c, .95, h) for d, c in (("M 70 50 C 66 68 50 82 29 90", RING_), ("M 64 48 C 58 64 46 76 29 84", "2fa89a"))]; [s.put(oval(x, y, 3.4), "e8c890", fat=2, ink=1) for x, y in ((71, 49), (29, 88))]
@view("casimiro", "anchor")
def _(s): s.put([limb((50, 20), (50, 100), w=(8, 9)), tape("M 14 76 C 18 110 82 110 86 76", 9, 11, 9), pts((4, 84), (12, 62), (28, 82)), pts((72, 82), (88, 62), (96, 84)), limb((30, 34), (70, 34), w=(7, 7))], "5a6684", fat=4, shine=.8); s.put(oval(50, 14, 9), "5a6684", cut=oval(50, 14, 4.4), fat=2.4, ink=1.2)
@view("casimiro", "cup")
def _(s): s.put(oval(76, 60, 13, 15), CAPW, cut=oval(76, 60, 6.6, 8.6), fat=3, low=CAPL); s.put(smooth((26, 36), (50, 30), (74, 36), (72, 78), (64, 88), (36, 88), (28, 78)), CAPW, fat=8, low=CAPL); s.put(oval(50, 37, 23.6, 7), "5a3018", fat=2, ink=1); s.put(star(50, 62, 8, 3.8, 6), NAVY_, fat=2, ink=.8)

# ---------------------------------------------------------------- Zoraida: river taxi without the boat. Open life jacket, rolled jeans, rubber boots, goggles pushed up, a plait that is always behind her
ZSK, ZLO, ZVEST, ZVLO, ZTEAL, ZTLO, ZHAIR, ZJEAN, ZJLO, ZBOOT = "b8713f", "7e4526", "ff7a1c", "c8421a", "1fa8a0", "0c6a74", "2a1a2a", "3a6cb4", "1e3c74", "3a2a3a"
def grin(s, d0, d1, teeth="fffaf0", tongue=None):
    """A mouth: the outline d0 filled dark, teeth along d1, a tongue."""
    m = s.put(d0, "5a1020", ink=1.0, fat=3, shine=0, drop=False)
    if tongue is not None: s.flat(tongue, "f0607a", 1, m)
    if d1 is not None: s.flat(d1, teeth, 1, m)
def z_leg(s, x, side=False):
    s.put(limb((x, 72), (x, 88), (x, 101), w=(16, 13.4, 11)), ZJEAN, fat=6, low=ZJLO); s.put(box(x - 6.6, 95, x + 6.6, 100, 2), "8ab0e0", fat=2.4, ink=1, low=ZJLO); s.put(smooth((x - 7, 100), (x + 6, 100), (x + 9, 107), (x + 17, 111), (x + 17, 116), (x - 8, 116)) if side else smooth((x - 7, 100), (x + 7, 100), (x + 8.6, 110), (x + 8, 116), (x - 8, 116), (x - 8.6, 110)), ZBOOT, fat=4, shine=.7); s.flat(tape(pts((x - 8, 114.2), (x + (16.6 if side else 8), 114.2)), 1.7), ZVEST)
def z_arm(s, k, back=False):
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(64), 47), (X(73), 59), (X(80), 71), w=(11, 9, 7)), ZSK, fat=5, low=ZLO)
    if k == -1: s.put(limb((X(70.6), 56), (X(75.6), 63.6), w=(11, 10)), "ffd24a", fat=2, ink=1)
    s.put(limb((X(81.4), 74), (X(83.6), 81), w=(8.4, 6)), ZSK, fat=4, low=ZLO); s.put(limb((X(78.4), 75), (X(77.4), 80), w=(3.6, 2.8)), ZSK, fat=2, ink=1.1, low=ZLO)
def z_stripes(s, L): [s.flat(tape(d, 2.6), "ffe9a0", .95) for d in L]
@view("zoraida", "front")
def _(s):
    [z_leg(s, x) for x in (41, 59)]; [z_arm(s, k) for k in (-1, 1)]; s.put(smooth((36, 46), (50, 42), (64, 46), (64, 58), (62, 70), (64, 80), (50, 83), (36, 80), (38, 70), (36, 58)), "fff4e4", fat=12, low="d8c4c8")
    for k in (-1, 1): X = lambda x: 50 + k * (x - 50); s.put(smooth((X(54), 42), (X(65), 45.6), (X(68), 57), (X(66), 77), (X(55), 78.4), (X(54), 62)), ZVEST, fat=5, low=ZVLO); z_stripes(s, [f"M {X(54.6)} 56 L {X(67)} 55", f"M {X(55.4)} 69.6 L {X(66)} 69"])
    s.put(box(44, 61, 56, 65.4, 1), "39405a", fat=1.6, ink=1); s.put(limb((50, 45), (50, 39), w=(9, 9)), ZLO, fat=4); s.put(smooth((35, 24), (39, 13), (50, 10), (61, 13), (65, 24), (62, 34), (56, 41), (50, 43), (44, 41), (38, 34)), ZSK, fat=11, low="9a5a32"); [s.put(oval(x, 28.6, 3, 4.2), ZSK, fat=2, ink=1.2) for x in (34.4, 65.6)]; [s.put(oval(x, 34.4, 1.6), "ffd24a", fat=1.2, ink=.8) for x in (34, 66)]
    for x, d in ((43, 12), (57, -12)): lids(s, eye(s, x, 27.4, 3.7, (0, .1), iris="3a2214"), x, 27.4, 3.7, ZSK, .22, .10, d)
    [s.put(tape(d, 1.4, 2.4, .8), ZHAIR, fat=1, ink=.5, drop=False) for d in ("M 37 21.6 L 46.6 23.8", "M 63 21.6 L 53.4 23.8")]; s.put(smooth((48, 28), (52, 28), (53.4, 33), (50, 34.4), (46.6, 33)), "c88050", fat=2, ink=.8, drop=False); grin(s, smooth((41.6, 35), (50, 36.8), (58.4, 35), (55, 40), (45, 40)), smooth((42.2, 35.2), (50, 36.8), (57.8, 35.2), (55.4, 37.6), (44.6, 37.6)))
    s.put(smooth((34, 22), (36, 10), (50, 3), (64, 10), (66, 22), (60, 17), (50, 15), (40, 17)), ZTEAL, fat=6, low=ZTLO); s.put(limb((35, 17), (50, 12.4), (65, 17), w=(3, 3, 3)), "39405a", fat=1.4, ink=1); [s.put(oval(x, 13, 6, 4.8, d), "ffd070", fat=3, ink=1.4, shine=1) for x, d in ((43, -8), (57, 8))]
@view("zoraida", "side")
def _(s):
    z_leg(s, 50, True); s.put(limb((38, 24), (31, 34), (30, 50), (34, 62), w=(8, 7.4, 2.6)), ZHAIR, fat=4, shine=.7); s.put(oval(32.4, 55, 3, 2.2, -14), "ffd24a", fat=1.6, ink=1)
    s.put(smooth((40, 46), (50, 42), (59, 47), (63, 57), (60, 70), (62, 80), (50, 83), (39, 80), (39, 68), (37, 56)), "fff4e4", fat=12, low="d8c4c8"); s.put(smooth((42, 43), (55, 43), (62, 50), (65, 60), (63, 77), (50, 79), (38, 77), (37, 60), (38, 49)), ZVEST, fat=8, low=ZVLO); z_stripes(s, ["M 37.4 56 L 64 56", "M 38 69.6 L 63.4 69.6"])
    s.put(limb((49, 45), (51, 39), w=(9, 9)), ZLO, fat=4); s.put(smooth((36, 24), (40, 12), (52, 10), (61, 14), (63, 24), (62, 34), (57, 41), (50, 42), (42, 38), (37, 32)), ZSK, fat=11, low="9a5a32"); lids(s, eye(s, 58, 27.4, 3.2, (.5, .1), iris="3a2214"), 58, 27.4, 3.2, ZSK, .22, .10, -12); s.put(tape("M 62.6 22 L 54 23.8", 1.4, 2.4, .8), ZHAIR, fat=1, ink=.5, drop=False); s.put(smooth((62, 27), (65, 31), (66.4, 33.6), (61.4, 34.4)), "c88050", fat=2, ink=.8); s.put(tape("M 62.6 36.4 C 59 38.8 56 38.4 54 36.4", 1.2), "6a1420", fat=.6, ink=.6, drop=False); s.put(oval(48.6, 28.6, 3.2, 4.4), ZSK, fat=2, ink=1.2, low=ZLO); s.put(oval(48.4, 34.6, 1.6), "ffd24a", fat=1.2, ink=.8)
    s.put(smooth((35, 24), (36, 10), (50, 3), (62, 9), (64, 18), (54, 17), (46, 21), (40, 26)), ZTEAL, fat=6, low=ZTLO); s.put(smooth((37, 21), (31, 24), (27, 32), (35, 29)), ZTEAL, fat=3, low=ZTLO); s.put(limb((37, 18), (50, 14), (61, 12), w=(3, 3, 3)), "39405a", fat=1.4, ink=1); s.put(oval(62, 12, 3.6, 5, 14), "ffd070", fat=3, ink=1.4, shine=1)
    s.put(limb((49, 48), (47, 60), (51, 72), w=(11, 9, 7)), ZSK, fat=5, low=ZLO); s.put(limb((51.8, 75), (53, 82), w=(8.4, 6)), ZSK, fat=4, low=ZLO); s.put(limb((55.4, 76), (56.8, 80.6), w=(3.6, 2.8)), ZSK, fat=2, ink=1.1, low=ZLO)
@view("zoraida", "back")
def _(s):
    [z_leg(s, x) for x in (41, 59)]; [z_arm(s, k) for k in (-1, 1)]; s.put(smooth((36, 46), (50, 42), (64, 46), (64, 58), (62, 70), (64, 80), (50, 83), (36, 80), (38, 70), (36, 58)), "fff4e4", fat=12, low="d8c4c8"); s.put(smooth((35, 45.6), (50, 42), (65, 45.6), (68, 57), (66, 77), (50, 79), (34, 77), (32, 57)), ZVEST, fat=9, low=ZVLO); z_stripes(s, ["M 32.6 55.4 L 67.4 55.4", "M 33.8 69.4 L 66.2 69.4"])
    s.put(smooth((35, 24), (39, 13), (50, 10), (61, 13), (65, 24), (62, 34), (56, 40), (50, 41), (44, 40), (38, 34)), ZHAIR, fat=9, shine=.6); [s.put(oval(x, 28.6, 3, 4.2), ZSK, fat=2, ink=1.2) for x in (34.4, 65.6)]; s.put(smooth((34, 24), (36, 10), (50, 3), (64, 10), (66, 24), (58, 29), (50, 30), (42, 29)), ZTEAL, fat=8, low=ZTLO); s.put(limb((35, 18), (50, 22), (65, 18), w=(3, 3, 3)), "39405a", fat=1.4, ink=1)
    s.put(limb((50, 30), (50, 44), (50, 62), w=(9, 8, 3)), ZHAIR, fat=4, shine=.7); [s.flat(tape(f"M 45.6 {y} L 50 {y + 3} L 54.4 {y}", .5, 1, .5), "6a4a6a", .8) for y in (36, 41, 46, 51)]; s.put(oval(50, 55.6, 3.2, 2.2), "ffd24a", fat=1.6, ink=1); [s.put(smooth((50, 28), (50 + 8 * k, 27), (50 + 11 * k, 35), (50 + 3 * k, 31)), ZTEAL, fat=3, low=ZTLO) for k in (1, -1)]
@view("zoraida", "motor")
def _(s):
    s.put(limb((66, 40), (12, 40), w=(3.4, 3)), STEEL, fat=2, low="7886a4", shine=.9); [s.put(turn(smooth((0, 0), (4, -3), (12, -4.6), (14, 0), (9, 4), (3, 3)), q, (0, 0), 1, (10, 40)), "ffc23a", fat=3, ink=1.1, low="d07a1a") for q in (80, 200, 320)]; s.put(oval(10, 40, 3.6), "e8543a", fat=3, ink=1.2, shine=.8); s.put(limb((66, 46), (54, 56), w=(3, 3.4)), "39405a", fat=1.6, ink=1); s.put(box(64, 30, 88, 52, 4), "e23a2a", fat=6, low="8a1420", shine=.6); [s.flat(box(67, y, 77, y + 1.6, .5), "3a0c14", .9) for y in (35, 38.6, 42.2, 45.8)]; s.put(box(66, 24, 82, 31, 2), "39405a", fat=3, ink=1.3); s.put(oval(83, 41, 4.8), "39405a", fat=2, ink=1.2, drop=False); s.put(oval(83, 41, 2), GOLD, fat=1.4, ink=.8, drop=False)

# ---------------------------------------------------------------- Shapi: bark, leaves, bat ears, all grin; the right foot is a foot, the left one a hoof that points backwards
SBARK, SLO, SMOSS, SHEAD, SHLO = "8a5a3a", "4a2c2a", "58b848", "9a6844", "5a3630"
def s_arm(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(62), 58), (X(73), 70), (X(80), 84), w=(9, 7, 5.6)), SBARK, fat=3.4, low=SLO); s.put(limb((X(81), 86), (X(83), 94), w=(7.4, 5)), SBARK, fat=3, low=SLO); s.put(limb((X(78), 87), (X(76.6), 92), w=(3.2, 2.4)), SBARK, fat=1.6, ink=1.1, low=SLO)
def s_foot(s, x, back=False): s.put(limb((x + 3, 86), (x - 1, 98), (x, 108), w=(10, 8, 6.6)), SBARK, fat=4, low=SLO); s.put(smooth((x - 5, 105), (x + 5, 105), (x + 8, 113), (x + 6, 116), (x - 7, 116), (x - 8, 112)), SBARK, fat=4, low=SLO); back or [s.flat(oval(x - 5 + 3.2 * i, 114.4, 1.3), "ffe0b0") for i in range(4)]
def s_hoof(s, x, d=0, back=False): s.put(limb((x - 3, 86), (x + 1, 97), (x, 107), w=(10, 8, 6)), "b07a4a", fat=4, low=SLO); s.put(smooth((x - 5, 104), (x + 5, 104), (x + 7 + d, 115), (x + 5 + d, 116), (x - 6 + d, 116), (x - 7 + d * .4, 114)), "2a1c24", fat=3, shine=.9); back and s.flat(tape(f"M {x} 107 L {x} 116", 1, 1.6, 2), "0c0810", 1)
def s_crown(s, back=False): [leaf(s, x, y, l, d, "6cd04a" if l > 20 else SMOSS) for d, l, x, y in ((-160, 20, 34, 18), (-20, 20, 66, 18), (-135, 22, 40, 14), (-45, 22, 60, 14), (-112, 22, 46, 13), (-68, 22, 54, 13), (-90, 20, 50, 15))]; back or (s.put(oval(43, 15, 3), "f0442e", fat=2.4, ink=1, shine=.9), s.put(oval(57, 15.6, 2.4), "f0442e", fat=2, ink=1, shine=.9))
def s_skirt(s): [leaf(s, x, y, l, d, SMOSS) for d, x, y, l in ((78, 38, 80, 18), (100, 50, 82, 20), (118, 62, 80, 18), (62, 32, 78, 14), (132, 68, 78, 14), (88, 44, 82, 18), (110, 57, 82, 18))]
def s_ears(s, inside=True):
    s.put([smooth((22, 36), (8, 29), (3, 17), (17, 23), (28, 30)), smooth((78, 36), (92, 29), (97, 17), (83, 23), (72, 30))], "a86c44", fat=4, low=SLO)
    if inside: s.flat([smooth((20, 33), (11, 27), (7, 21), (17, 26)), smooth((80, 33), (89, 27), (93, 21), (83, 26))], "e0986a", .8)
@view("shapi", "front")
def _(s):
    s_foot(s, 38); s_hoof(s, 62, 0, True); [s_arm(s, k) for k in (-1, 1)]; b = s.put(smooth((38, 54), (50, 50), (62, 54), (68, 70), (64, 86), (56, 92), (44, 92), (35, 86), (32, 70)), SBARK, fat=11, low=SLO); folds(s, b, "4a2c2a", "M 42 56 C 38 68 40 78 42 90", "M 50 54 C 52 66 48 78 50 90", "M 58 56 C 62 68 60 78 58 88", w=1.2, a=.7); s.flat(smooth((48, 66), (52, 65), (54, 69), (51, 73), (47, 71)), "3a2024", .9, b); s_skirt(s); s_ears(s)
    h = s.put(smooth((21, 32), (30, 17), (50, 12), (70, 17), (79, 32), (72, 48), (50, 56), (28, 48)), SHEAD, fat=14, low=SHLO); folds(s, h, "4a2c2a", "M 26 38 C 24 32 26 26 30 21", "M 74 38 C 76 32 74 26 70 21", w=1.2, a=.7)
    for x, r, t in ((37, 6.6, 12), (63, 7.6, -10)): lids(s, eye(s, x, 30, r, (0, .15), iris="ff9a1c", white="fff6a0"), x, 30, r, SHEAD, .20, .0, t)
    s.put(smooth((47, 33), (53, 33), (56, 39.6), (50, 41.6), (44, 39.6)), "b87a50", fat=3, ink=.9, drop=False); grin(s, smooth((27, 40.6), (38, 44.4), (50, 45.4), (62, 44.4), (73, 40), (66, 49), (50, 53), (34, 49)), None); [s.flat(p, "fff0c0") for p in [pts((31 + 6.4 * i, 42.8 + 2.1 * np.sin(np.pi * (i + .5) / 6.2)), (36.6 + 6.4 * i, 42.8 + 2.1 * np.sin(np.pi * (i + 1.2) / 6.2)), (34 + 6.4 * i, 47.6 + 1.6 * np.sin(np.pi * i / 5))) for i in range(6)]]; s_crown(s)
@view("shapi", "side")
def _(s):
    s.put(limb((47, 86), (43, 97), (46, 107), w=(10, 8, 6)), "b07a4a", fat=4, low=SLO); s.put(smooth((50, 103), (42, 103), (34, 114), (33, 116), (50, 116), (52, 110)), "2a1c24", fat=3, shine=.9); s.put(limb((52, 86), (55, 97), (52, 107), w=(10, 8, 6.6)), SBARK, fat=4, low=SLO); s.put(smooth((47, 105), (57, 104), (64, 110), (71, 113), (70, 116), (47, 116), (45, 111)), SBARK, fat=4, low=SLO); s.flat(oval(68, 114, 1.4), "ffe0b0")
    b = s.put(smooth((40, 54), (50, 50), (59, 54), (65, 70), (62, 86), (55, 92), (44, 92), (37, 86), (36, 70)), SBARK, fat=11, low=SLO); folds(s, b, "4a2c2a", "M 45 54 C 42 68 44 78 45 90", "M 56 56 C 60 68 58 78 56 88", w=1.2, a=.7); [leaf(s, x, y, l, d, SMOSS) for d, x, y, l in ((62, 38, 78, 14), (118, 62, 78, 14), (80, 42, 81, 18), (100, 57, 81, 18), (90, 49, 82, 19))]
    h = s.put(smooth((25, 34), (32, 19), (49, 12), (66, 17), (75, 30), (74, 44), (62, 53), (46, 55), (31, 48)), SHEAD, fat=14, low=SHLO); lids(s, eye(s, 66, 29.6, 6.2, (.5, .15), iris="ff9a1c", white="fff6a0"), 66, 29.6, 6.2, SHEAD, .20, .0, -10); s.put(smooth((73, 33), (78, 35), (80, 39), (75, 41), (71, 39)), "b87a50", fat=3, ink=.9); grin(s, smooth((52, 42.6), (62, 45), (74, 43.6), (72, 48.6), (62, 51.6)), None); [s.flat(pts((56 + 5.6 * i, 43.8), (60.8 + 5.6 * i, 44.4), (58.6 + 5.6 * i, 48.4)), "fff0c0") for i in range(3)]
    s.put(smooth((45, 38), (32, 32), (22, 18), (37, 21), (49, 29)), "a86c44", fat=4, low=SLO); s.flat(smooth((43, 35), (33, 29), (27, 21.6), (38, 24.4)), "e0986a", .8); [leaf(s, x, y, l, d, "6cd04a" if l > 20 else SMOSS) for d, l, x, y in ((-158, 20, 36, 19), (-24, 19, 63, 18), (-132, 22, 42, 15), (-50, 22, 57, 15), (-108, 22, 47, 14), (-76, 22, 52, 14))]; s.put(oval(60, 16.6, 3), "f0442e", fat=2.4, ink=1, shine=.9)
    s.put(limb((49, 58), (46, 70), (51, 84), w=(9, 7, 5.6)), SBARK, fat=3.4, low=SLO); s.put(limb((51.6, 86), (53, 94), w=(7.4, 5)), SBARK, fat=3, low=SLO); s.put(limb((55, 87), (57, 92), w=(3.2, 2.4)), SBARK, fat=1.6, ink=1.1, low=SLO)
@view("shapi", "back")
def _(s):
    s_foot(s, 62, True); s_hoof(s, 38); [s_arm(s, k) for k in (-1, 1)]; b = s.put(smooth((38, 54), (50, 50), (62, 54), (68, 70), (64, 86), (56, 92), (44, 92), (35, 86), (32, 70)), SBARK, fat=11, low=SLO); folds(s, b, "4a2c2a", "M 43 56 C 39 68 41 78 43 90", "M 57 56 C 61 68 59 78 57 88", w=1.2, a=.7); s_skirt(s); s_ears(s, False)
    h = s.put(smooth((21, 32), (30, 17), (50, 12), (70, 17), (79, 32), (72, 48), (50, 56), (28, 48)), SHEAD, fat=14, low=SHLO); folds(s, h, "4a2c2a", "M 34 24 C 30 34 32 42 36 50", "M 50 24 C 52 34 48 44 50 53", "M 66 24 C 70 34 68 42 64 50", w=1.2, a=.7); s_crown(s, True)
@view("shapi", "lamp")
def _(s):
    s.put(tape("M 40 28 C 30 6 70 6 60 28", 3), STEEL, fat=1.6, ink=1); s.put(box(30, 28, 70, 38, 3), "39405a", fat=3, ink=1.3); s.put(box(34, 37, 66, 82, 4), "ffe890", fat=8, ink=1.3, shine=.9); s.put(smooth((50, 46), (58, 62), (50, 74), (42, 62)), "ff8a2a", fat=4, ink=0); s.put(box(28, 81, 72, 93, 3), "39405a", fat=3, ink=1.3)

# ---------------------------------------------------------------- Aurelia: a yellow raincoat like a bell, hair like a storm front, a barometer that always says rain
USK, ULO, UCOAT, UCLO, UHAIR, UHLO, UBOOT, UBLO = "c98a5c", "9a5c3e", "ffd62e", "e8941a", "3a2230", "1c1024", "f0442e", "a81c28"
def u_leg(s, x, side=False):
    s.put(limb((x, 84), (x, 93), (x, 102), w=(9, 8, 7.4)), USK, fat=3.4, low=ULO); s.put(smooth((x - 7, 98), (x + 6, 98), (x + 8, 106), (x + 16, 110), (x + 16, 116), (x - 8, 116)) if side else smooth((x - 7, 98), (x + 7, 98), (x + 8, 108), (x + 8, 116), (x - 8, 116), (x - 8, 108)), UBOOT, fat=4.4, shine=.9, low=UBLO); s.put(box(x - 7.6, 97, x + 7, 100.4, 1.4), "ff7a5a", fat=1.6, ink=1, low=UBLO)
def u_arm(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(62), 50), (X(72), 61), (X(79), 72), w=(12, 12, 12.6)), UCOAT, fat=5, low=UCLO, shine=.6); s.put(limb((X(80.6), 76), (X(82.6), 83), w=(8.2, 6)), USK, fat=4, low=ULO); s.put(limb((X(77.6), 77), (X(76.4), 82), w=(3.6, 2.8)), USK, fat=2, ink=1.1, low=ULO)
def u_curls(s, L): [s.flat(tape(d, .3, 1, .3), "8a5a70", .8) for d in L]
@view("aurelia", "front")
def _(s):
    [u_leg(s, x) for x in (42, 58)]; [u_arm(s, k) for k in (-1, 1)]; s.put([oval(33, 34, 13), oval(27, 22, 12), oval(37, 11, 12), oval(50, 8, 11), oval(63, 11, 12), oval(73, 22, 12), oval(67, 34, 13), oval(50, 24, 22)], UHAIR, fat=7, shine=.5, low=UHLO); u_curls(s, ["M 19 23 C 19 16 25 13 30 15", "M 32 6 C 36 3 42 4 44 7", "M 57 4 C 62 3 67 6 67 11", "M 22 34 C 21 39 26 44 31 43", "M 78 28 C 80 32 78 39 74 42"])
    b = s.put(smooth((39, 47), (50, 44), (61, 47), (67, 66), (74, 86), (62, 91), (50, 92), (38, 91), (26, 86), (33, 66)), UCOAT, fat=13, low=UCLO, shine=.6); [s.flat(tape(d, .4, 1.4, .8), "b86a14", .6, b) for d in ("M 50 48 L 50 91", "M 38 68 C 36 76 33 82 32 88", "M 62 68 C 64 76 67 82 68 88")]; [s.put(oval(53.4, y, 1.9), UBOOT, fat=1.4, ink=.8, drop=False) for y in (60, 69, 78)]; s.put(smooth((60, 73), (69, 72), (70.6, 81), (61.4, 82.4)), "ffe26a", fat=2, ink=.9, drop=False)
    s.put([smooth((38, 47), (50, 50), (47, 56), (36, 53)), smooth((62, 47), (50, 50), (53, 56), (64, 53))], "ffe26a", fat=2.4, ink=1); s.flat(tape("M 42 53 C 43 58 44 60 45 62", 1), "8a5a14"); s.flat(tape("M 57 53 C 54 58 49 60 45.6 62", 1), "8a5a14"); s.put(oval(45, 66, 5.6), "ffd24a", fat=2.4, ink=1.2, shine=.9); s.flat(oval(45, 66, 4), "fffaf0"); s.flat(pts((41.4, 66), (45, 62), (45, 66)), "8ac8ff"); s.flat(tape("M 45 66 L 42.8 63.8", 1), "e0202a")
    s.put(smooth((35, 30), (37, 19), (50, 14), (63, 19), (65, 30), (61, 40), (50, 45.6), (39, 40)), USK, fat=11, low="b06e48"); [lids(s, eye(s, x, 28.6, 4, (.1, -.2), iris="5a3418"), x, 28.6, 4, "b87450", .12, 0, 0) for x in (42.6, 57.4)]; [s.put(tape(d, 1, 1.9, .7), UHAIR, fat=.8, ink=.4, drop=False) for d in ("M 37 22.4 C 40 19.6 44 19.8 46.4 21.6", "M 53.6 21.6 C 56 19.8 60 19.6 63 22.4")]
    s.put(smooth((48, 29.6), (52, 29.6), (53.2, 34.4), (50, 36), (46.8, 34.4)), "d89a6c", fat=2.4, ink=.8, drop=False); grin(s, smooth((42.6, 37.4), (50, 39), (57.4, 37.4), (54, 42.4), (46, 42.4)), smooth((43, 37.6), (50, 39), (57, 37.6), (54.4, 40), (45.6, 40))); s.put([smooth((x - 1.8, 42), (x, 38.6), (x + 1.8, 42), (x, 45)) for x in (34.6, 65.4)], "8ae0ff", fat=1.4, ink=.8)
@view("aurelia", "side")
def _(s):
    u_leg(s, 50, True); s.put([oval(30, 32, 13), oval(26, 20, 12), oval(36, 9, 12), oval(50, 7, 10.6), oval(60, 11, 9), oval(43, 36, 11), oval(44, 22, 19)], UHAIR, fat=7, shine=.5, low=UHLO); u_curls(s, ["M 17 21 C 18 14 24 11 28 13", "M 36 3 C 40 1 46 2 48 5", "M 20 34 C 19 39 25 44 30 42", "M 34 20 C 36 26 34 32 38 38"])
    b = s.put(smooth((41, 47), (50, 44), (58, 48), (63, 64), (71, 86), (60, 91), (48, 92), (36, 90), (29, 85), (36, 64)), UCOAT, fat=13, low=UCLO, shine=.6); [s.flat(tape(d, .4, 1.4, .8), "b86a14", .6, b) for d in ("M 42 66 C 40 76 37 82 36 88", "M 58 66 C 60 76 63 82 64 88")]; s.put(smooth((42, 46), (56, 46), (61, 52), (52, 56), (41, 53)), "ffe26a", fat=2.4, ink=1); s.put(smooth((60, 62), (64, 62), (65, 69), (61.4, 70)), "ffd24a", fat=2, ink=1)
    s.put(smooth((44, 30), (45, 18), (54, 13), (62, 18), (64.6, 28), (63.4, 37), (58, 44), (51, 44), (46, 38)), USK, fat=10, low="b06e48"); lids(s, eye(s, 59.4, 28.6, 3.4, (.5, -.1), iris="5a3418"), 59.4, 28.6, 3.4, "b87450", .12, 0, 0); s.put(tape("M 63.6 22.6 C 61 19.8 58 19.8 55.6 21.8", 1, 1.9, .7), UHAIR, fat=.8, ink=.4, drop=False); s.put(smooth((63, 28.6), (66.4, 32.6), (67.6, 35), (62.4, 36)), "d89a6c", fat=2.2, ink=.8); s.put(tape("M 63 38.4 C 60 41 57 40.6 55 38.4", 1.2), "6a1420", fat=.6, ink=.6, drop=False); s.put(smooth((46.4, 42), (48, 38.4), (49.6, 42), (48, 45)), "8ae0ff", fat=1.4, ink=.8)
    s.put(limb((49, 51), (47, 62), (51, 73), w=(12, 12, 12.6)), UCOAT, fat=5, low=UCLO, shine=.6); s.put(limb((51.8, 77), (53, 84), w=(8.2, 6)), USK, fat=4, low=ULO); s.put(limb((55.4, 78), (56.8, 82.6), w=(3.6, 2.8)), USK, fat=2, ink=1.1, low=ULO)
@view("aurelia", "back")
def _(s):
    [u_leg(s, x) for x in (42, 58)]; [u_arm(s, k) for k in (-1, 1)]; b = s.put(smooth((39, 47), (50, 44), (61, 47), (67, 66), (74, 86), (62, 91), (50, 92), (38, 91), (26, 86), (33, 66)), UCOAT, fat=13, low=UCLO, shine=.6); [s.flat(tape(d, .4, 1.4, .8), "b86a14", .6, b) for d in ("M 50 60 L 50 91", "M 38 68 C 36 76 33 82 32 88", "M 62 68 C 64 76 67 82 68 88")]; s.put(smooth((38, 47), (62, 47), (65, 54), (50, 58), (35, 54)), "ffe26a", fat=2.4, ink=1)
    s.put([oval(33, 34, 13), oval(27, 22, 12), oval(37, 11, 12), oval(50, 8, 11), oval(63, 11, 12), oval(73, 22, 12), oval(67, 34, 13), oval(50, 37, 13), oval(50, 24, 22)], UHAIR, fat=8, shine=.5, low=UHLO); u_curls(s, ["M 19 23 C 19 16 25 13 30 15", "M 32 6 C 36 3 42 4 44 7", "M 57 4 C 62 3 67 6 67 11", "M 22 34 C 21 39 26 44 31 43", "M 78 28 C 80 32 78 39 74 42", "M 40 20 C 38 26 42 31 48 30", "M 58 24 C 62 28 60 35 55 37"])
@view("aurelia", "umbrella")
def _(s):
    s.put(limb((50, 30), (50, 104), w=(3, 3)), "a8652f", fat=1.4, ink=1.1); s.put(tape("M 50 103 C 50 113 40 113 40 105", 3), "a8652f", fat=1.6, ink=1.1); u = s.put(smooth((12, 14), (22, 30), (50, 42), (78, 30), (88, 14), (69, 18), (50, 14), (31, 18)), "8a4ae0", fat=8, low="4a1a9a", shine=.5); folds(s, u, "3a1078", "M 20 16 C 28 28 40 36 50 41", "M 50 15 L 50 41", "M 80 16 C 72 28 60 36 50 41", w=1.4, a=.8); s.put(smooth((13, 14), (30, 10), (50, 8), (70, 10), (87, 14), (69, 18), (50, 15), (31, 18)), "7ad4ff", fat=2, ink=1, shine=.8)
@view("aurelia", "cloud")
def _(s):
    s.put(limb((52, 60), (47, 80), (54, 100), w=(2.2, 2.2, 2.2)), RED, fat=1, ink=.9); s.put([oval(30, 42, 16), oval(48, 30, 19), oval(68, 38, 16), oval(52, 48, 20, 12), oval(80, 48, 11), oval(20, 50, 10)], "f4f8ff", fat=12, low="8a9cd0", shine=.4); [lids(s, eye(s, x, 41, 4, (-.4, .4)), x, 41, 4, "c8d4f0", .34, 0, t) for x, t in ((42, 14), (59, -14))]; s.flat(tape("M 44 54 C 48 50 53 50 57 54", 1.2, 1.7, 1.2), "2a3468")

# ---------------------------------------------------------------- Mama Béa: a ring suit under her mother's best cloth, a belt she won on Sunday, arms that carry bales on weekdays
BSK, BLO, BSUIT, BSLO, BCLOTH, BCLO, BLACE = "945c3c", "643c2c", "18b0a0", "0a5a66", "f0562a", "a01c34", "f0342e"
def b_dots(s, m, L): [(s.flat(oval(x, y, r), "ffd84a", 1, m), s.flat(oval(x, y, r * .66), "2a3a9a", 1, m), s.flat(oval(x, y, r * .3), "ffffff", 1, m)) for x, y, r in L]
def b_leg(s, x, side=False, back=False):
    s.put(limb((x, 82), (x, 92), (x, 100), w=(17, 15, 12)), BSK, fat=7, low=BLO); s.put(smooth((x - 8, 94), (x + 7, 94), (x + 7.4, 106), (x + 14, 110), (x + 14, 116), (x - 9, 116)) if side else smooth((x - 8, 94), (x + 8, 94), (x + 8, 107), (x + 9.6, 116), (x - 9.6, 116), (x - 8, 107)), "f4f0ff", fat=5, low="b0a8d0", shine=.6)
    if not back: [s.flat(tape(pts((x + (4 if side else -3.6), y), (x + (7.4 if side else 3.6), y + 1.4)), 1), BLACE) for y in (98, 102, 106)]
def b_arm(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(66), 49), (X(77), 61), (X(84), 72), w=(16, 14.4, 11)), BSK, fat=7, low=BLO); s.put(box(min(X(79), X(90)), 70, max(X(79), X(90)), 75, 2, 28 * -k), "ffd84a", fat=2.4, ink=1.2); s.put(limb((X(86), 77), (X(88), 85), w=(10.4, 8)), BSK, fat=5, low=BLO); s.put(limb((X(82.4), 78), (X(81), 83.4), w=(4.6, 3.6)), BSK, fat=2.4, ink=1.2, low=BLO)
def b_wrap(s, back=False):
    X = lambda *L: smooth(*[(100 - x if back else x, y) for x, y in L]); s.put([X((56, 11), (62, -1), (73, 0), (71, 9)), X((57, 12), (72, 8), (78, 15), (66, 19))], BCLOTH, fat=5, low=BCLO); m = s.put(smooth((34, 24), (36, 11), (50, 5), (64, 11), (66, 24), (62, 28), (50, 27 if back else 20), (38, 28)), BCLOTH, fat=9, low=BCLO); b_dots(s, m, ((41, 14, 3.6), (52, 10.6, 3.6), (37, 22, 2.4), (62, 19, 2.6)) if not back else ((43, 15, 3.6), (55, 18, 3.6), (39, 24, 2.4))); back or s.put(oval(59.4, 11.6, 3.8), "ffd84a", fat=3, ink=1.2, shine=.9)
def b_belt(s, x0, x1, front=True):
    s.put(smooth((x0, 74), ((x0 + x1) / 2, 77), (x1, 74), (x1 + .4, 81), ((x0 + x1) / 2, 85), (x0 - .4, 81)), "5a2a1a", fat=3, ink=1.3)
@view("bea", "front")
def _(s):
    c = s.put(smooth((36, 46), (64, 46), (76, 66), (79, 96), (68, 102), (50, 98), (32, 102), (21, 96), (24, 66)), BCLOTH, fat=8, low=BCLO); b_dots(s, c, ((27, 90, 5), (73, 90, 5))); [b_leg(s, x) for x in (39, 61)]; [b_arm(s, k) for k in (-1, 1)]
    b = s.put(smooth((33, 48), (50, 44), (67, 48), (71, 62), (73, 78), (66, 88), (50, 92), (34, 88), (27, 78), (29, 62)), BSUIT, fat=16, low=BSLO, shine=.7); s.flat(smooth((41, 43), (59, 43), (56, 54), (50, 57), (44, 54)), BSK, 1, b); s.flat(tape("M 41 45 C 42 54 47 57 50 57 C 53 57 58 54 59 45", 1.4), "ffd84a", 1, b); g = np.random.default_rng(5); [s.flat(star(x, y, r, r * .3, 4), "e8fff4", .9, b) for x, y, r in zip(g.uniform(32, 68, 14), g.uniform(58, 73, 14), g.uniform(1, 2, 14))]
    b_belt(s, 27, 73); s.put(oval(50, 79.6, 9.6, 8.4), GOLD, fat=4, shine=1, low="d07a14"); s.put(oval(50, 79.6, 6.6, 5.6), "e8445a", fat=3, ink=.9, drop=False); s.put(star(50, 79.6, 5, 2.2, 5), "fff2b0", fat=2, ink=.7, drop=False); [s.put(oval(x, 77.6, 3.2), GOLD, fat=2, ink=1, shine=1) for x in (35, 65)]
    s.put(limb((50, 47), (50, 40), w=(12, 11)), BLO, fat=5); s.put(smooth((36, 28), (39, 16), (50, 12), (61, 16), (64, 28), (61, 38), (50, 44), (39, 38)), BSK, fat=11, low="744630"); [s.put(oval(x, 36.6, 2.7), GOLD, fat=2, ink=1, shine=1) for x in (35, 65)]
    [lids(s, eye(s, x, 27.4, 3.5, (.1, -.1), iris="3a2018"), x, 27.4, 3.5, "b0305a", .32, .08, t) for x, t in ((43.4, 6), (56.6, -8))]; [s.put(tape(d, 1.2, 2.1, .7), "1c1016", fat=.8, ink=.3, drop=False) for d in ("M 38.4 23 C 41 21.2 44.6 21.4 47 23", "M 53 21.4 C 55.6 19 59.4 19 62 21.4")]; s.put(smooth((47.8, 28), (52.2, 28), (54, 33), (50, 34.6), (46, 33)), "8a583c", fat=3, ink=.8, drop=False); grin(s, smooth((42.6, 36), (50, 37.6), (58.6, 35.2), (55, 40.4), (46.4, 40.8)), smooth((43, 36.2), (50, 37.6), (58.2, 35.4), (54.6, 38.4), (46.4, 39)))
    b_wrap(s)
@view("bea", "side")
def _(s):
    c = s.put(smooth((40, 45), (52, 45), (46, 60), (40, 80), (36, 100), (24, 100), (25, 78), (31, 58)), BCLOTH, fat=8, low=BCLO); b_dots(s, c, ((31, 90, 4.6), (33, 74, 4))); b_leg(s, 51, True); s.put(smooth((39, 48), (50, 44), (60, 49), (66, 60), (69, 74), (65, 86), (52, 91), (38, 87), (34, 76), (36, 60)), BSUIT, fat=15, low=BSLO, shine=.7); b_belt(s, 34, 69); s.put(smooth((65, 72), (70, 73), (71, 80), (69, 87), (65, 86)), GOLD, fat=2.4, ink=1.1, shine=.9)
    s.put(limb((49, 47), (51, 40), w=(12, 11)), BLO, fat=5); s.put(smooth((36, 27), (40, 15), (52, 12), (61, 16), (63.4, 27), (62, 37), (57, 43), (49, 43), (41, 38)), BSK, fat=11, low="744630"); lids(s, eye(s, 57.6, 27.4, 3.1, (.5, -.1), iris="3a2018"), 57.6, 27.4, 3.1, "b0305a", .32, .08, -6); s.put(tape("M 62 21.8 C 59.6 19.8 56.4 20 54 21.8", 1.2, 2.1, .7), "1c1016", fat=.8, ink=.3, drop=False); s.put(smooth((62, 27.4), (65.2, 31), (66.4, 33.6), (61.2, 34.6)), "8a583c", fat=2.4, ink=.8); s.put(tape("M 62.4 37 C 59.4 39.4 56.4 39 54.4 36.6", 1.2), "6a1420", fat=.6, ink=.6, drop=False); s.put(oval(47.6, 36.6, 2.7), GOLD, fat=2, ink=1, shine=1)
    s.put([smooth((38, 9), (34, -1), (45, -1), (47, 8)), smooth((38, 12), (26, 7), (28, 17), (38, 18))], BCLOTH, fat=5, low=BCLO); m = s.put(smooth((34, 24), (35, 11), (49, 5), (61, 10), (65, 19), (54, 20.6), (47, 28), (39, 30)), BCLOTH, fat=9, low=BCLO); b_dots(s, m, ((46, 13, 3.6), (57, 13, 2.6), (39, 22, 2.8)))
    s.put(limb((49, 51), (47, 63), (51, 74), w=(16, 14.4, 11)), BSK, fat=7, low=BLO); s.put(box(45.4, 72, 57.4, 77, 2), "ffd84a", fat=2.4, ink=1.2); s.put(limb((52, 79), (53.6, 87), w=(10.4, 8)), BSK, fat=5, low=BLO); s.put(limb((56, 80), (57.6, 85.4), w=(4.6, 3.6)), BSK, fat=2.4, ink=1.2, low=BLO)
@view("bea", "back")
def _(s):
    [b_leg(s, x, back=True) for x in (39, 61)]; [b_arm(s, k) for k in (-1, 1)]; s.put(limb((50, 47), (50, 40), w=(12, 11)), BLO, fat=5); s.put(smooth((36, 28), (39, 16), (50, 12), (61, 16), (64, 28), (61, 38), (50, 43), (39, 38)), BSK, fat=11, low="744630"); [s.put(oval(x, 36.6, 2.7), GOLD, fat=2, ink=1, shine=1) for x in (35, 65)]
    c = s.put(smooth((36, 46), (50, 44), (64, 46), (76, 66), (79, 96), (68, 102), (50, 98), (32, 102), (21, 96), (24, 66)), BCLOTH, fat=12, low=BCLO); b_dots(s, c, ((30, 90, 5.4), (70, 90, 5.4), (50, 86, 5.4), (36, 70, 5), (63, 70, 5), (50, 56, 4.6))); folds(s, c, "8a1428", "M 40 50 C 38 66 40 84 38 98", "M 58 50 C 62 66 60 84 62 98", w=1.4, a=.6); b_wrap(s, True)

# ---------------------------------------------------------------- Dieudonné: three colours, never four. Mustard, violet, white, and a hat that knows it
DSK, DLO, DSUIT, DSLO, DVIO, DVLO, DWH, DWLO = "7a4a30", "4c2a22", "ffb41e", "c8701a", "7a2ad0", "3e1488", "fbf6ff", "b4a8d8"
def d_leg(s, x, side=False):
    s.put(smooth((x - 6, 76), (x + 6, 76), (x + 5, 92), (x + 5.4, 104), (x - 5.4, 104), (x - 5, 92)), DSUIT, fat=6, low=DSLO); s.flat(tape(pts((x + (3 if side else 0), 80), (x + (3 if side else 0), 103)), .7), "c8701a", .8, s.last); s.put(box(x - 4, 102, x + 4, 108, 1), DVIO, fat=3, low=DVLO, ink=1.2)
    s.put(smooth((x - 7, 107), (x + 3, 106.4), (x + 12, 110), (x + 18, 113.6), (x + 17, 116.4), (x - 7.4, 116.4)) if side else smooth((x - 5, 106), (x + 5, 106), (x + 6.6, 113), (x + 5.8, 116.6), (x - 5.8, 116.6), (x - 6.6, 113)), DWH, fat=4, low=DWLO, shine=.8)
    s.put(smooth((x + 9.6, 110), (x + 18, 113.6), (x + 17, 116.2), (x + 9, 116.2)) if side else smooth((x - 5.4, 112), (x + 5.4, 112), (x + 5.4, 116.4), (x - 5.4, 116.4)), DVIO, fat=2, low=DVLO, ink=.9, drop=False, shine=.8)
def d_arm(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(63), 51), (X(71), 63), (X(77.6), 74), w=(10.6, 9, 8)), DSUIT, fat=5, low=DSLO); s.put(limb((X(77.6), 74), (X(79), 76.6), w=(8.6, 8.4)), DWH, fat=2.4, ink=1.1, low=DWLO); s.put(limb((X(80.4), 79), (X(83), 86.6), w=(7.2, 5.6)), DSK, fat=4, low=DLO); s.put(limb((X(77.6), 80), (X(77), 85), w=(3.4, 2.6)), DSK, fat=2, ink=1.1, low=DLO)
def d_hat(s, x, a, side=False, k=1):
    R = lambda *L: smooth(*[(x + k * (np.cos(a) * u - np.sin(a) * v), 19 + np.sin(a) * u + np.cos(a) * v) for u, v in L]); w = 13.6
    s.put(R((-w, 0), (-w - .4, -8), (-9, -15.6), (0, -17.4), (9, -15.6), (w + .4, -8), (w, 0)), DVIO, fat=9, low=DVLO, shine=.8); s.put(R((-w - .2, -6.6), (0, -5.4), (w + .2, -6.6), (w, -.6), (0, .8), (-w, -.6)), DSUIT, fat=2.4, low=DSLO, ink=1.1, drop=False); s.put(R((-22, -2.6), (-14, -1), (0, 0), (14, -1), (22, -2.6), (20, 1.4), (0, 3.6), (-20, 1.4)), DVIO, fat=3, low=DVLO, shine=.8)
def d_jacket(s, back=False):
    b = s.put(smooth((36, 49), (50, 45.6), (64, 49), (62.6, 58), (60.4, 65), (63.4, 74), (65.6, 82.6), (50, 84.6), (34.4, 82.6), (36.6, 74), (39.6, 65), (37.4, 58)), DSUIT, fat=13, low=DSLO)
    if back: s.flat(tape("M 50 47 L 50 84", .8), "a85a14", .9, b); return
    s.put(pts((43.6, 47), (56.4, 47), (50.6, 66), (49.4, 66)), DVIO, fat=2, low=DVLO, ink=.9, drop=False); [s.put(pts((50 + k * 5.4, 45), (50 + k * 11.6, 49), (50 + k * 9, 53.6), (50 + k * 10.4, 55), (50 + k * .6, 68)), "ffc648", fat=2, low=DSLO, ink=.9, drop=False) for k in (-1, 1)]; [s.put(oval(50, y, 1.7), DVIO, fat=1.4, ink=.8, drop=False, shine=.9) for y in (69.6, 75)]; s.flat(tape("M 50 77 L 49.6 84", .8), "a85a14", .9, b)
    s.put(smooth((58, 57.6), (57.4, 53), (59.4, 54.8), (61, 52), (62.4, 57.6)), DVIO, fat=1.6, low=DVLO, ink=.8, drop=False); [s.flat(tape(pts((x, 76), (x + 7, 76.6)), 1.4), "a85a14", .9, b) for x in (36.4, 56.8)]
def d_neck(s): s.put(limb((50, 48), (50, 41), w=(8, 7.6)), DLO, fat=4); [s.put(pts((50, 48.6), (50 + k * 6.4, 44), (50 + k * 6, 48.4), (50 + k * 2.6, 51)), DWH, fat=1.6, low=DWLO, ink=.9, drop=False) for k in (-1, 1)]
def d_specs(s, L): [s.put(oval(x, 28.4, rx, ry), DVIO, cut=oval(x, 28.4, rx - 1.1, ry - 1.1), fat=1, ink=.5, drop=False, shine=.8) for x, rx, ry in L]
@view("dieudonne", "front")
def _(s):
    [d_leg(s, x) for x in (43, 57)]; [d_arm(s, k) for k in (-1, 1)]; d_neck(s); d_jacket(s); d_neck(s)
    [s.put(oval(50 + 13.4 * k, 29.4, 2.4, 3.8), DSK, fat=2, ink=1.1, low=DLO) for k in (-1, 1)]; s.put(smooth((37, 27), (39, 17), (50, 14), (61, 17), (63, 27), (60.4, 36), (54, 43.4), (50, 44.4), (46, 43.4), (39.6, 36)), DSK, fat=11, low=DLO)
    [lids(s, eye(s, x, 28.4, 3.3, (.05, .1), iris="3a2018"), x, 28.4, 3.3, "8a583c", .40, .06, t) for x, t in ((43.6, 2), (56.4, -2))]; d_specs(s, ((43.6, 5.4, 4.8), (56.4, 5.4, 4.8))); s.flat(tape("M 48.8 27.6 C 49.4 26.6 50.6 26.6 51.2 27.6", 1.1), DVIO)
    [s.put(tape(d, .7, 1.5, .6), "1c1016", fat=.6, ink=.3, drop=False) for d in ("M 38.8 23.4 C 41 21.8 45 21.6 47.4 22.6", "M 52.6 21.4 C 55 19.8 59 20 61.2 22")]; s.put(smooth((48.2, 28), (51.8, 28), (53.4, 34), (50, 35.8), (46.6, 34)), "8a583c", fat=3, ink=.8, drop=False)
    s.put(tape("M 44.6 37.6 C 47 36.6 49 36.6 50 37.2 C 51 36.6 53 36.6 55.4 37.6", .5, 1.1, .5), "1c1016", fat=.4, ink=.3, drop=False); s.put(tape("M 45.6 40 C 49 41.8 53 41.2 55.6 39", .5, 1.4, .5), "5a1a1c", fat=.6, ink=.4, drop=False); d_hat(s, 50, -.12)
@view("dieudonne", "side")
def _(s):
    d_leg(s, 49, True); s.put(limb((49, 48), (50.6, 41), w=(8, 7.6)), DLO, fat=4); s.put(smooth((42, 49), (50, 46), (57.4, 50), (59.4, 58), (57.6, 65), (60, 74), (62.6, 83), (49, 85), (35.6, 83), (39.6, 74), (42.6, 65), (40.6, 57)), DSUIT, fat=12, low=DSLO); s.put(pts((46, 45), (54, 44.4), (56.6, 48.6), (46, 49.4)), DWH, fat=1.6, low=DWLO, ink=.9, drop=False)
    s.put(smooth((36.6, 27), (39.6, 16), (51, 13.6), (60, 17), (62.4, 27), (61, 35), (59, 42), (55, 44.2), (49.4, 40.6), (41, 38)), DSK, fat=11, low=DLO); s.put(oval(48.6, 29.4, 2.8, 4), DSK, fat=2, ink=1.1, low=DLO); lids(s, eye(s, 57.6, 28.4, 2.8, (.5, .1), iris="3a2018"), 57.6, 28.4, 2.8, "8a583c", .40, .06, 0); d_specs(s, ((58.4, 4, 4.8),)); s.flat(tape(pts((54.4, 27.4), (48.4, 26.8)), 1), DVIO)
    s.put(tape("M 61.4 22.4 C 59.4 20.6 56.6 20.8 54.4 22.4", .6, 1.5, .7), "1c1016", fat=.6, ink=.3, drop=False); s.put(smooth((61, 27.4), (64, 31.4), (65.4, 34.6), (60.4, 35.6)), "8a583c", fat=2.4, ink=.8); s.put(tape("M 62.4 37.2 C 60.6 36.4 58.6 36.8 57.4 37.8", .5, 1.1, .5), "1c1016", fat=.4, ink=.3, drop=False); s.put(tape("M 61.6 40 C 59.6 41 57.8 40.6 56.6 39.2", .5, 1.3, .5), "5a1a1c", fat=.6, ink=.4, drop=False); d_hat(s, 49.4, 0, True)
    s.put(limb((48.6, 52), (47.4, 63), (49.6, 74), w=(10.6, 9, 8)), DSUIT, fat=5, low=DSLO); s.put(limb((49.6, 74), (50.2, 76.6), w=(8.6, 8.4)), DWH, fat=2.4, ink=1.1, low=DWLO); s.put(limb((50.8, 79), (52, 86.6), w=(7.2, 5.6)), DSK, fat=4, low=DLO); s.put(limb((54, 80), (55, 85), w=(3.4, 2.6)), DSK, fat=2, ink=1.1, low=DLO)
@view("dieudonne", "back")
def _(s):
    [d_leg(s, x) for x in (43, 57)]; [d_arm(s, k) for k in (-1, 1)]; d_jacket(s, True); s.put(limb((50, 48), (50, 41), w=(8, 7.6)), DLO, fat=4); s.put(box(43.6, 44, 56.4, 48.6, 2), DWH, fat=2, low=DWLO, ink=1.1); [s.put(oval(50 + 13.4 * k, 29.4, 2.4, 3.8), DSK, fat=2, ink=1.1, low=DLO) for k in (-1, 1)]; s.put(smooth((37, 27), (39, 17), (50, 14), (61, 17), (63, 27), (60.4, 36), (54, 42), (46, 42), (39.6, 36)), DSK, fat=11, low=DLO); d_hat(s, 50, -.12, k=-1)
@view("dieudonne", "cane")
def _(s): s.put(limb((50, 22), (50, 70), (50, 116), w=(4.4, 3.8, 3.2)), DVIO, fat=1.8, low=DVLO, ink=1.2, shine=.8); s.put(oval(50, 15, 6.4), DWH, fat=4, low=DWLO, shine=1); s.put(box(46.6, 20.6, 53.4, 25, 1), DSUIT, fat=1.6, ink=1, low=DSLO, shine=1); s.put(box(48, 111, 52, 117.4, 1), DSUIT, fat=1.2, ink=.9, low=DSLO)
@view("dieudonne", "glove")
def _(s): s.put([limb((50, 78), (50, 104), w=(22, 25)), smooth((36, 56), (64, 56), (65, 80), (36, 80))] + [limb((x, 60), (x + d, 26 + abs(x - 48) * .5), w=(8.4, 7)) for x, d in ((40, -6), (47.4, -1.4), (54.8, 3), (61.6, 9))] + [limb((38, 76), (24, 58), w=(9.4, 7.4))], DWH, fat=6, low=DWLO, shine=.7); s.put(box(37, 98, 63, 106, 2), DVIO, fat=2, low=DVLO, ink=1.1)

# ---------------------------------------------------------------- Merveille: a costume of bottle caps that weighs more than she does, a hood with five wires, one tooth missing and no wish to have it back
MSK, MLO, MUND, MUNL, MBOOT, MBLO = "8e5838", "5a3426", "4a2c6a", "22123e", "f2f2ff", "a8acd8"; MCAPS = (("ff3a2e", "a81428"), ("3a7cf0", "163a9a"), ("ffd22e", "c07818"), ("2cb86a", "0e6a48"), ("f6f6ff", "9aa0d0"), ("ff8a1e", "b8441a"))
def m_cap(s, x, y, r, i, sx=1.0): c, l = MCAPS[i % 6]; q = star(0, 0, r, r * .87, 12); s.put(np.stack([x + q[:, 0] * sx, y + q[:, 1]], 1), c, fat=2.6, low=l, ink=.9, shine=.9)
def m_caps(s, half, y0, y1, seed, mid=lambda y: 50.0, r=5.1):
    n = 0
    for k, y in enumerate(np.arange(y0, y1 + .1, 8.2)):
        w, c = half(y), mid(y)
        for t in np.radians(np.arange(-90 + (k % 2) * 11, 91, 22)): x = np.sin(t) * w; sx = max(.42, np.cos(t)); m_cap(s, c + x * .97, y, r, seed + n * 5 + k * 2 + n // 4, sx); n += 1
def m_boot(s, x, side=False):
    s.put(smooth((x - 8, 101), (x + 6, 101), (x + 8, 107), (x + 15, 111), (x + 15, 116.4), (x - 9, 116.4)) if side else smooth((x - 8, 101), (x + 8, 101), (x + 9.4, 110), (x + 9, 116.4), (x - 9, 116.4), (x - 9.4, 110)), MBOOT, fat=6, low=MBLO, shine=.7); s.flat(tape(pts((x - 9 if not side else x - 9, 112.6), (x + 9 if not side else x + 15, 112.6)), 1.4), "ff3a2e", 1, s.last)
def m_arm(s, k):
    X = lambda x: 50 + k * (x - 50); s.put(limb((X(64), 53), (X(76), 62), (X(84.6), 72), w=(13, 12, 10)), MUND, fat=6, low=MUNL); [m_cap(s, X(x), y, 4.6, i + (k > 0) * 2) for i, (x, y) in enumerate(((68, 53.6), (75, 57.6), (72, 63.4), (81, 63.4), (79, 70.4), (87.6, 69.6)))]
    s.put(limb((X(86.4), 75), (X(89), 82.6), w=(9, 7)), MSK, fat=4.6, low=MLO); s.put(limb((X(83), 76), (X(82), 81), w=(4, 3)), MSK, fat=2.2, ink=1.1, low=MLO)
def m_wires(s, L): [(s.put(limb((x0, y0), (x1, y1), w=(1.9, 1.6)), "c8d0e8", fat=1, ink=.9), m_cap(s, x1, y1, 4.7, i, sx)) for x0, y0, x1, y1, i, sx in L]
def m_barrel(y): return float(np.interp(y, [46, 50, 58, 68, 78, 88, 96, 102], [13, 17, 23.6, 27.4, 28, 25.6, 21, 16]))
def m_body(s, f): Ys = np.linspace(46, 102, 15); s.put(np.concatenate([np.stack([50 + f[1](Ys), Ys], 1), np.stack([50 - f[0](Ys[::-1]), Ys[::-1]], 1)]), MUND, fat=16, low=MUNL)
mb = np.vectorize(m_barrel)
@view("merveille", "front")
def _(s):
    [m_boot(s, x) for x in (39, 61)]; [m_arm(s, k) for k in (-1, 1)]; m_body(s, (mb, mb)); m_caps(s, m_barrel, 55, 100, 0); m_wires(s, ((38, 17, 27, 11, 1, 1), (43, 13, 37.6, 2.4, 2, 1), (50, 11, 50, -1.4, 5, 1), (57, 13, 62.4, 2.4, 0, 1), (62, 17, 73, 11, 3, 1)))
    s.put(limb((50, 50), (50, 44), w=(12, 11)), MUND, fat=5, low=MUNL); s.put(smooth((35, 29), (38, 16), (50, 10), (62, 16), (65, 29), (62, 38), (50, 46), (38, 38)), MUND, fat=9, low=MUNL); s.put(smooth((38.6, 29), (41, 21.4), (50, 19), (59, 21.4), (61.4, 29), (59.4, 37.6), (50, 44.4), (40.6, 37.6)), MSK, fat=9, low=MLO, drop=False)
    [m_cap(s, x, y, 4.3, i) for x, y, i in ((37.4, 27, 0), (40.4, 19.4, 4), (46.6, 15.4, 1), (53.4, 15.4, 5), (59.6, 19.4, 2), (62.6, 27, 3))]
    [eye(s, x, 28.6, 3.5, (0, .02), iris="3a2018") for x in (44.4, 55.6)]; [s.put(tape(d, .8, 1.7, .7), "1c1016", fat=.6, ink=.3, drop=False) for d in ("M 40.6 24.2 C 42.6 22.4 45.6 22.4 47.6 23.6", "M 52.4 23.6 C 54.4 22.4 57.4 22.4 59.4 24.2")]; s.put(smooth((48.2, 29.4), (51.8, 29.4), (53.2, 33.6), (50, 35), (46.8, 33.6)), "9a6444", fat=3, ink=.8, drop=False)
    grin(s, smooth((43.4, 36), (50, 37.2), (56.6, 36), (54.4, 40.6), (50, 41.8), (45.6, 40.6)), smooth((43.8, 36.2), (50, 37.2), (56.2, 36.2), (54.4, 38.6), (50, 39.2), (45.6, 38.6))); s.flat(box(50.6, 36.8, 52.8, 39.6, .4), "5a1020"); [s.flat(oval(x, y, .95), "ffd22e") for x, y in ((41.4, 33), (42.6, 35), (58.6, 33), (57.4, 35))]
@view("merveille", "side")
def _(s):
    m_boot(s, 49, True); m_body(s, (lambda y: mb(y) * .82, lambda y: mb(y) * .86)); m_caps(s, lambda y: m_barrel(y) * .84, 55, 100, 3, lambda y: 50.6); m_wires(s, ((47, 14, 42, 6, 1, .8), (50, 13, 49, .6, 2, .8), (51, 12, 51.4, -1.4, 5, .8)))
    s.put(limb((49, 50), (50, 44), w=(12, 11)), MUND, fat=5, low=MUNL); s.put(smooth((35.4, 28), (39, 16), (50, 10), (59.4, 15), (62, 22), (59, 32), (57, 42), (48, 45), (40, 40)), MUND, fat=9, low=MUNL); s.put(smooth((55.4, 21), (61.4, 20.4), (63.6, 29), (62.6, 37), (59, 43.4), (54, 42.6), (52.4, 32)), MSK, fat=7, low=MLO, drop=False)
    [m_cap(s, x, y, 4.3, i, sx) for x, y, i, sx in ((52, 28, 3, 1), (52.6, 19.4, 2, 1), (58, 15, 5, .7), (43.6, 22, 1, 1), (43.4, 32, 0, 1))]; eye(s, 59.4, 28.6, 2.9, (.5, .02), iris="3a2018"); s.put(tape("M 62.4 23.6 C 60.6 22 58.4 22.2 56.8 23.8", .8, 1.6, .7), "1c1016", fat=.6, ink=.3, drop=False); s.put(smooth((62.6, 29), (65.4, 31.6), (66.6, 33.8), (62, 34.8)), "9a6444", fat=2.4, ink=.8); s.put(tape("M 62.8 36.8 C 60.6 39.6 58.4 39.6 56.6 37", 1.4), "fffaf0", fat=.6, ink=.7, drop=False); [s.flat(oval(x, y, .95), "ffd22e") for x, y in ((56, 33), (57, 35))]
    s.put(limb((48.6, 53), (47, 63), (49.6, 72), w=(13, 12, 10)), MUND, fat=6, low=MUNL); [m_cap(s, x, y, 4.6, i) for i, (x, y) in enumerate(((45.6, 53), (52.4, 56), (44, 60.6), (50.6, 63.8), (46, 69), (53, 71)))]; s.put(limb((50.4, 75), (52, 82.6), w=(9, 7)), MSK, fat=4.6, low=MLO); s.put(limb((54.4, 76), (55.4, 81), w=(4, 3)), MSK, fat=2.2, ink=1.1, low=MLO)
@view("merveille", "back")
def _(s):
    [m_boot(s, x) for x in (39, 61)]; [m_arm(s, k) for k in (-1, 1)]; m_body(s, (mb, mb)); m_caps(s, m_barrel, 55, 100, 2); m_wires(s, ((38, 17, 27, 11, 3, 1), (43, 13, 37.6, 2.4, 0, 1), (50, 11, 50, -1.4, 5, 1), (57, 13, 62.4, 2.4, 2, 1), (62, 17, 73, 11, 1, 1)))
    s.put(limb((50, 50), (50, 44), w=(12, 11)), MUND, fat=5, low=MUNL); s.put(smooth((35, 29), (38, 16), (50, 10), (62, 16), (65, 29), (62, 38), (50, 45), (38, 38)), MUND, fat=9, low=MUNL); [m_cap(s, x, y, 4.3, i) for x, y, i in ((40, 24, 0), (46.6, 17, 4), (53.4, 17, 1), (60, 24, 2), (50, 25.6, 5), (44, 32.6, 3), (56, 32.6, 0))]
@view("merveille", "slingshot")
def _(s): s.put([limb((50, 112), (50, 66), w=(11, 10)), limb((50, 68), (34, 48), (30, 22), w=(10, 9, 9)), limb((50, 68), (66, 48), (70, 22), w=(10, 9, 9))], "a8683a", fat=5, low="5e3420", shine=.6); [s.put(box(x - 6, 24, x + 6, 32, 2), MUNL, fat=2, ink=1.1) for x in (30.4, 69.6)]; s.put(limb((31, 28), (50, 46), (69, 28), w=(3.2, 3, 3.2)), "2a2030", fat=1.4, ink=1); s.put(box(43, 41, 57, 50, 2), "7a3a22", fat=2, ink=1.1); m_cap(s, 50, 92, 6.4, 0)

# ---------------------------------------------------------------- Tonton: evening dress from a taller man, two different socks, a cloud of white hair, and a double bass that used to be his front door
TSK, TLO, TCO, TCL, TWH, TWL, THA, THL, TRED, TRL = "8e5a3c", "5c382c", "343a6c", "181a38", "fffaf4", "b8b4d0", "f2f2fa", "a4a6c8", "f0442e", "9a1a24"; TSOCK = (("f0442e", "9a1a24"), ("2fa8d8", "1a5a9a"))
def t_leg(s, x, i, side=False):
    s.put(smooth((x - 5.8, 74), (x + 5.8, 74), (x + 4.8, 90), (x + 4.8, 101), (x - 4.8, 101), (x - 4.8, 90)), TCO, fat=6, low=TCL); s.flat(tape(pts((x + (3 if side else 0), 80), (x + (3 if side else 0), 100)), .7), "14162e", .8, s.last); s.put(box(x - 3.8, 99, x + 3.8, 108, 1), TSOCK[i][0], fat=3, low=TSOCK[i][1], ink=1.2)
    s.put(smooth((x - 6.6, 108), (x + 2, 106.6), (x + 9, 110), (x + 16, 112.6), (x + 16.4, 116.4), (x - 7, 116.4)) if side else smooth((x - 4.8, 106.6), (x + 4.8, 106.6), (x + 6.4, 113), (x + 5.6, 116.6), (x - 5.6, 116.6), (x - 6.4, 113)), "24223a", fat=4, low="0e0c1c", shine=1)
def t_arm(s, k): X = lambda x: 50 + k * (x - 50); s.put(limb((X(62), 52), (X(70), 64), (X(76.4), 75), w=(10.4, 9, 8.2)), TCO, fat=5, low=TCL); s.put(limb((X(76.4), 75), (X(78), 78), w=(8.6, 8.4)), TWH, fat=2.4, ink=1.1, low=TWL); s.put(limb((X(79.2), 80), (X(82), 88), w=(7.4, 5.8)), TSK, fat=4, low=TLO); s.put(limb((X(76.4), 81), (X(75.8), 86), w=(3.5, 2.7)), TSK, fat=2, ink=1.1, low=TLO)
def t_neck(s): s.put(limb((50, 49), (50, 42), w=(8.4, 8)), TLO, fat=4)
def t_coat(s):
    s.put([smooth((36, 70), (44, 72), (43, 92), (37, 97), (33, 90)), smooth((64, 70), (56, 72), (57, 92), (63, 97), (67, 90))], TCL, fat=4, low="0e1024")
    s.put(smooth((42, 48), (58, 48), (60, 62), (58, 76), (50, 79), (42, 76), (40, 62)), TWH, fat=7, low=TWL); [s.put(oval(50, y, 1.3), TCO, fat=1, ink=.6, drop=False, shine=.8) for y in (59, 65, 71)]
    for k in (-1, 1): q = lambda *L: [(50 + k * u, v) for u, v in L]; s.put(smooth(*q((5.4, 47.6), (13, 50), (14.2, 58), (12.6, 68), (13.6, 77.4), (8, 77), (4.4, 72.6), (7.4, 62), (7.8, 54))), TCO, fat=6, low=TCL); s.put(pts(*q((4.6, 47), (9.6, 49.6), (10.8, 57), (7.6, 66), (6.4, 56))), "4a5290", fat=2, low=TCL, ink=.8, drop=False)
def t_bow(s, x=50, w=1.0): s.put([smooth((x, 50.4), (x - 8 * w, 46.8), (x - 8.4 * w, 54.4)), smooth((x, 50.4), (x + 8 * w, 46.8), (x + 8.4 * w, 54.4))], TRED, fat=3, low=TRL, ink=1.1); s.put(oval(x, 50.6, 2.1 * w, 2.3), TRED, fat=2, low=TRL, ink=.9, drop=False)
def t_cloud(s, L): s.put([oval(x, y, r) for x, y, r in L], THA, fat=5, low=THL, ink=1.3)
def t_shut(s, x, w=2.9): s.put(tape(f"M {x - w} 28.4 C {x - w * .5} 31 {x + w * .5} 31 {x + w} 28.4", .7, 1.5, .7), "2a141a", fat=.5, ink=.3, drop=False)
def t_spec(s, L): [s.put(oval(x, 28.8, rx, ry), "ffe9b0", cut=oval(x, 28.8, rx - 1.0, ry - 1.0), fat=1, ink=.5, drop=False, shine=.8) for x, rx, ry in L]
@view("tonton", "front")
def _(s):
    [t_leg(s, x, i) for i, x in enumerate((43, 57))]; [t_arm(s, k) for k in (-1, 1)]; t_neck(s); t_coat(s); t_bow(s)
    t_cloud(s, ((36.4, 24, 5), (38.4, 16.6, 5.6), (45, 11.6, 6), (55, 11.6, 6), (61.6, 16.6, 5.6), (63.6, 24, 5), (50, 14, 7))); [s.put(oval(50 + 13.2 * k, 30.4, 2.5, 3.9), TSK, fat=2, ink=1.1, low=TLO) for k in (-1, 1)]; s.put(smooth((37.4, 28), (40, 20), (50, 18), (60, 20), (62.6, 28), (60.6, 37), (55, 44), (50, 45.4), (45, 44), (39.4, 37)), TSK, fat=11, low="74482f")
    t_cloud(s, ((41, 17.4, 3.6), (46.8, 15.6, 4), (53.2, 15.6, 4), (59, 17.4, 3.6))); [t_shut(s, x) for x in (43.8, 56.2)]; t_spec(s, ((43.8, 5.3, 4.9), (56.2, 5.3, 4.9))); s.flat(tape("M 48.8 28 C 49.4 27 50.6 27 51.2 28", 1), "ffe9b0")
    [s.put(tape(d, 1.0, 2.4, .9), THA, fat=1, low=THL, ink=.6, drop=False) for d in ("M 38.6 23.6 C 41 20.6 45 20.8 47.6 23", "M 52.4 23 C 55 20.8 59 20.6 61.4 23.6")]; s.put(smooth((48, 28.6), (52, 28.6), (54, 35), (50, 37), (46, 35)), "9a6648", fat=3, ink=.8, drop=False)
    s.put(tape("M 44.6 41.6 C 48 43.4 52 43.4 55.4 41.6", .5, 1.2, .5), "4a141c", fat=.6, ink=.4, drop=False); s.put(smooth((42, 39.6), (45, 36.8), (50, 37.4), (55, 36.8), (58, 39.6), (54, 40.8), (50, 39.6), (46, 40.8)), THA, fat=2, low=THL, ink=.8, drop=False)
@view("tonton", "side")
def _(s):
    s.put(smooth((40, 66), (47, 68), (45, 88), (37, 98), (33, 92)), TCL, fat=4, low="0e1024"); t_leg(s, 49, 0, True); t_neck(s); s.put(smooth((52, 48), (57, 51), (59.4, 60), (58, 74), (52, 77)), TWH, fat=5, low=TWL); s.put(smooth((41.6, 50), (49, 47), (55, 49.6), (56.4, 58), (54, 68), (55, 77), (46, 78), (39.8, 72), (41, 64), (39.6, 57)), TCO, fat=11, low=TCL); t_bow(s, 57.2, .42)
    t_cloud(s, ((38, 26, 5.4), (39, 18, 6), (46, 12, 6.4), (54.4, 12.6, 5.8), (47, 19, 8), (40.6, 32.6, 4))); s.put(smooth((42, 30), (47, 20), (57, 18.6), (61.4, 23), (62.2, 30), (61, 37), (58.6, 43), (54.6, 45), (49.4, 41.6), (44, 38)), TSK, fat=10, low="74482f"); s.put(oval(48.6, 30.4, 2.9, 4.1), TSK, fat=2, ink=1.1, low=TLO); t_cloud(s, ((50, 18.4, 4.4), (56.6, 16.6, 3.8), (45.6, 24.4, 4)))
    t_shut(s, 58.4, 2.2); t_spec(s, ((59, 3.9, 4.9),)); s.flat(tape(pts((55, 28), (48.6, 27.4)), .9), "ffe9b0"); s.put(tape("M 62.4 23 C 60.2 20.8 57.4 21 55.2 23", .9, 2.3, 1), THA, fat=1, low=THL, ink=.6, drop=False); s.put(smooth((61, 28), (64.6, 32), (66, 35.4), (60.6, 37)), "9a6648", fat=2.4, ink=.8); s.put(tape("M 61.8 41.8 C 60 42.8 58 42.4 57 41.4", .5, 1.1, .5), "4a141c", fat=.6, ink=.4, drop=False); s.put(smooth((64.4, 38), (60, 36.8), (54.8, 39.6), (58, 40.8), (63.4, 40.6)), THA, fat=2, low=THL, ink=.8, drop=False)
    s.put(limb((48.6, 53), (47.2, 64), (49.4, 75), w=(10.4, 9, 8.2)), TCO, fat=5, low=TCL); s.put(limb((49.4, 75), (50, 78), w=(8.6, 8.4)), TWH, fat=2.4, ink=1.1, low=TWL); s.put(limb((50.8, 80), (52, 88), w=(7.4, 5.8)), TSK, fat=4, low=TLO); s.put(limb((54, 81), (55, 86), w=(3.5, 2.7)), TSK, fat=2, ink=1.1, low=TLO)
@view("tonton", "back")
def _(s):
    [t_leg(s, x, 1 - i) for i, x in enumerate((43, 57))]; [t_arm(s, k) for k in (-1, 1)]; t_neck(s); [s.put(smooth((50, 66), (50 + k * 13, 68), (50 + k * 15, 86), (50 + k * 12, 97), (50 + k * 4, 92), (50 + k * 1, 78)), TCO, fat=6, low=TCL) for k in (-1, 1)]; b = s.put(smooth((36.6, 50), (50, 46.6), (63.4, 50), (62.6, 59), (60.6, 67), (62, 73), (50, 74), (38, 73), (39.4, 67), (37.4, 59)), TCO, fat=12, low=TCL); s.flat(tape("M 50 49 L 50 73", .8), "14162e", .9, b)
    [s.put(oval(x, 71, 1.4), "ffe9b0", fat=1, ink=.7, drop=False, shine=.9) for x in (45, 55)]; s.put(box(44, 45.4, 56, 49.6, 2), TWH, fat=2, low=TWL, ink=1.1); [s.put(oval(50 + 13.2 * k, 30.4, 2.5, 3.9), TSK, fat=2, ink=1.1, low=TLO) for k in (-1, 1)]; s.put(smooth((39, 30), (50, 26), (61, 30), (58, 40), (50, 43), (42, 40)), TSK, fat=8, low=TLO)
    t_cloud(s, ((36.4, 24, 5), (38.4, 16.6, 5.6), (45, 11.6, 6), (55, 11.6, 6), (61.6, 16.6, 5.6), (63.6, 24, 5), (50, 20, 9), (42, 27, 6.4), (58, 27, 6.4), (50, 31, 6.4), (43.4, 33.4, 4), (56.6, 33.4, 4)))
@view("tonton", "bass")
def _(s):
    s.put(limb((50, 104), (50, 113), w=(3, 3)), "c8d0e8", fat=1, ink=1); s.put(oval(50, 114, 6), "2c2c40", fat=3, cut=oval(50, 114, 3.6), shine=.7); s.put(oval(50, 114, 1.6), "c8d0e8", fat=1, ink=.7)
    b = s.put(smooth((50, 46), (61, 48), (67, 56), (64, 64.6), (66, 71), (75, 80), (75, 95), (65, 104), (50, 106), (35, 104), (25, 95), (25, 80), (34, 71), (36, 64.6), (33, 56), (39, 48)), "e8813a", fat=8, low="9a3a1c", shine=.7); s.flat(smooth((25, 80), (34, 71), (37, 78), (34, 92), (30, 100), (24.6, 94)), "2f8ae0", .95, b); s.flat(smooth((75, 80), (66, 71), (63, 80), (66, 94), (70, 100), (75.4, 94)), "ffce3a", .95, b)
    [s.put(oval(x, y, 1), "ffe0b0", fat=.8, ink=.4, drop=False) for x, y in ((39, 52), (61, 52), (37.6, 68), (62.4, 68), (40, 101), (60, 101))]; [s.put(tape(d, .8, 1.8, .8), "2a1020", fat=1, ink=0, drop=False, shine=0) for d in ("M 41 75 C 38 79 45 83 42 88", "M 59 75 C 62 79 55 83 58 88")]; s.put(oval(68.4, 86, 2.4), "d8b04a", fat=1.6, ink=.8, shine=1)
    s.put(pts((47.4, 10), (52.6, 10), (54, 73), (46, 73)), "4a2a20", fat=2.4, shine=.6, low="2a1614"); [s.flat(tape(pts((48.2 + 1.2 * i, 11), (47 + 2 * i, 93)), .55), "fff2d0") for i in range(4)]; s.put(smooth((43, 86), (57, 86), (58, 91), (42, 91)), "ffe0a8", fat=2, ink=1); s.put(oval(50, 6, 5), "4a2a20", fat=3, shine=.7); s.put(oval(50, 6, 2), "e8813a", fat=1.4, ink=.8, drop=False); [s.put(limb((50 + k * 3, y), (50 + k * 11, y - 1.4), w=(2.2, 3)), "c8d0e8", fat=1.2, ink=.9) for k, y in ((-1, 13), (1, 15), (-1, 18), (1, 20))]
@view("tonton", "bow")
def _(s): s.put(limb((48, 14), (52, 60), (49, 108), w=(3, 3.2, 4)), "8a4a2a", fat=1.6, ink=1.2, low="4a2420"); s.put(tape("M 45.4 15 L 44.6 106", 1.6), TWH, fat=.8, ink=.8, low=TWL); s.put(box(43, 98, 51, 107, 1.4), "2c2c40", fat=2, ink=1); s.put(oval(49, 110, 2.6), "d8b04a", fat=1.6, ink=.9, shine=1)

def one(hero, out):
    canvas(W, TALL, 2); L.EDGE = 1.5; L.FIT = (.92, 4.0, 9.4); [m.__dict__.update({v: getattr(L, v) for v in ("N", "SS", "S", "T", "U", "yy", "xx", "EDGE", "FIT")}) for m in (cast_lib, sys.modules[__name__])]
    os.makedirs(f"{out}/{hero}", exist_ok=True); ims = {}
    for name, f in VIEWS[hero].items(): s = Plain(GROUND[hero]); f(s); ims[name] = s.done(); cv2.imwrite(f"{out}/{hero}/{name}.png", ims[name])
    cv2.imwrite(f"{out}/{hero}/sheet.jpg", np.hstack([cv2.resize(i, (400, 500), interpolation=cv2.INTER_AREA) for i in ims.values()]), [cv2.IMWRITE_JPEG_QUALITY, 90]); print(hero, *ims)
if __name__ == "__main__": [one(h, "review/reference") for h in sys.argv[1:] or VIEWS]

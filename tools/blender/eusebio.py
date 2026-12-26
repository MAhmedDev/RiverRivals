"""Don Eusebio, who wears the iron house (Iquitos). Measured off review/reference/eusebio.   tools/build_models.sh sculpted eusebio
blender -b --factory-startup --python-exit-code 1 --python tools/blender/eusebio.py -- <folder> [bare]      bare: without spanner and door, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.86 / 117                                       # metres in one point of his drawing, where he is 117 high with the chimney and stands at 116
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from his middle, height in the drawing, to his right
IRON, DARK, RUST, SHUT, TILE, RAIL, SKIN_, WHITE, BOOT, STEEL_, GOLD_, NIGHT = V(.36, .43, .53), V(.05, .06, .10), V(.42, .15, .05), V(.05, .33, .22), V(.66, .27, .10), V(.085, .11, .18), V(.54, .29, .165), V(.88, .85, .80), V(.86, .60, .04), V(.52, .56, .64), V(.95, .66, .20), V(.02, .025, .05)
R_ = np.random.default_rng(214)                      # the number of the piece that is missing

J = dict(root=V(0, 0, 0), hips=at(0, 92, 0), spine=at(0, 82, 0), chest=at(0, 66, 0), neck=at(-1, 49, 0), head=at(-1, 44, 0), cape1=at(-24, 60, 0), cape2=at(-24, 70, 0), cape3=at(-24, 80, 0), skirt_f=at(20, 92, 0), skirt_b=at(-20, 92, 0), hair=at(0, 20, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(-1, 55, 29 * z), "fore_" + q: at(-2, 66, 38.5 * z), "hand_" + q: at(0, 79, 42 * z), "leg_" + q: at(-1, 91, 11 * z), "shin_" + q: at(-1, 100, 11 * z), "foot_" + q: at(-1, 109, 11 * z)})
J["prop"] = at(2, 85, 42); J["prop_l"] = at(2, 85, -42)
f = Figure(J, dict(prop_l="hand_l"))
one = lambda c, k=.10, q=5: (lambda P, N: c * (1 + k * noise(P, q, 1)[:, None]))
def iron(tone=1.0, rust=.35, seed=0):
    """Painted plates that have crossed an ocean: rust creeps in from below and out of the joints."""
    def g(P, N): r = smooth(.30, .85, noise(P, 7, seed) * .6 + noise(P, 19, seed + 2) * .4 + rust - .25)[:, None]; return IRON * tone * (1 + .07 * noise(P, 13, seed)[:, None]) * (1 - r) + RUST * r
    return g

# ---- the walls: nine plates in front and behind, six on each side, none quite straight
f.add(box(at(0, 70.5, 0), V(20.4, 21, 27.6) * S), DARK, METAL, "chest", rough=.8, share=.3)
COLS, ROWS = [(-29.5, -13), (-13, 13), (13, 29.5)], [(48, 60.5), (60.5, 77), (77, 93)]
def plate(c, half, out, tone, rust, seed):
    """A plate with a bevel, a little askew; out: the axis it looks along (0 forward, 2 sideways)."""
    M = rot((1, 0, 0) if out == 0 else (0, 0, 1), R_.uniform(-.9, .9)) @ rot((0, 1, 0), R_.uniform(-.8, .8)); f.add(box(c, half, M, bevel=.45), iron(tone, rust, seed), METAL, "chest", rough=.42, metal=.30, share=.35)
def rivet(c, out): M = np.eye(3)[:, [1, 0, 2]] if out == 0 else np.eye(3)[:, [0, 2, 1]]; f.add(ball(c, V(1.15, 1.15, 1.15) * S, n=8), STEEL_, METAL, "chest", rough=.3, metal=.5, share=.12)
n_ = 0
for s_ in (1, -1):
    for i, (z0, z1) in enumerate(COLS):
        for j, (y0, y1) in enumerate(ROWS):
            n_ += 1
            if i == 1 and (s_ == 1 and j == 1 or s_ == -1 and j > 0): continue          # the window; the place where the front door was
            wide = 1 + .035 * j; plate(at(20.9 * s_, (y0 + y1) / 2, (z0 + z1) / 2 * wide), V(.9, (y1 - y0) / 2 - .35, (z1 - z0) / 2 * wide - .35) * S, 0, R_.uniform(.86, 1.16), .62 if (i, j, s_) in ((2, 0, 1), (0, 2, 1), (0, 1, -1), (2, 2, -1)) else .22, n_)
            for z in (z0 + 2.2, z1 - 2.2):
                for y in (y0 + 2.4, y1 - 2.4): rivet(at(22.0 * s_, y, z * wide), 0)
    for i, (x0, x1) in enumerate(((-21, 0), (0, 21))):
        for j, (y0, y1) in enumerate(ROWS):
            n_ += 1; plate(at((x0 + x1) / 2, (y0 + y1) / 2, 29.2 * s_ * (1 + .03 * j)), V((x1 - x0) / 2 - .35, (y1 - y0) / 2 - .35, .9) * S, 2, R_.uniform(.86, 1.16), .6 if (i + j + (s_ > 0)) % 4 == 0 else .2, n_)
            for x in ((x0 + 2.4,) if i == 0 else (x1 - 2.4,)):
                for y in (y0 + 2.4, y1 - 2.4): rivet(at(x, y, 30.4 * s_ * (1 + .03 * j)), 2)
f.add(box(at(0, 48.2, 0), V(22, 1.3, 30.4) * S, bevel=.5), iron(.75, .2, 40), METAL, "chest", rough=.45, metal=.3, share=.5)

# ---- a window with the light on and a cat in it, shutters
f.add(box(at(20.6, 69, 0), V(.6, 7.4, 9.4) * S), V(1.0, .66, .22), GLOW, "chest", rough=.4, glow=.85, share=.3)
for y, z, h, w in ((61.2, 0, 1.1, 11.4), (77.2, 0, 1.4, 12.2), (69.2, -10.6, 8.4, 1.1), (69.2, 10.6, 8.4, 1.1), (69.2, 0, 7.6, .55), (68.4, 0, .55, 9.6)): f.add(box(at(21.8, y, z), V(1.0 if h > .6 and w > .6 else .5, h, w) * S, bevel=.4), NIGHT * 2.2, WOOD, "chest", rough=.6, share=.25)
cat = [ball(at(21.4, 74.4, 5.0), V(.9, 3.2, 3.6) * S, n=20), ball(at(21.6, 71.0, 4.0), V(1.0, 2.1, 2.3) * S, n=16), tube([at(21.4, 75.6, 1.8), at(21.5, 76.0, -1.2), at(21.5, 74.4, -2.6)], np.array([.8, .8, .6]) * S, n=8, m=10)] + [tube([at(21.6, 70, 4.0 + 1.3 * k), at(21.6, 67.6, 4.0 + 1.7 * k)], np.array([.9, .2]) * S, n=8, m=6) for k in (1, -1)]
f.add(clay(cat, voxel=.006, soft=2), V(.035, .02, .03), CLOTH, "chest", rough=.9, share=.6)
for k in (1, -1):
    M = rot((0, 1, 0), 24 * k); c = at(23.6, 69.4, 16.0 * k); f.add(box(c, V(.7, 9.4, 4.9) * S, M, bevel=.4), one(SHUT), WOOD, "chest", rough=.55, share=.3)
    for i in range(6): f.add(box(c + M @ (V(.9, 6.8 - 2.7 * i, 0) * S), V(.55, .95, 3.8) * S, M @ rot((0, 0, 1), 24), bevel=.3), SHUT * 1.35, WOOD, "chest", rough=.55, share=.12)
# behind: the empty doorway, and the mat with the key under it
for y, z, h, w in ((61.4, 0, 1.3, 11.6), (77, -10.6, 16, 1.2), (77, 10.6, 16, 1.2)): f.add(box(at(-22.0, y, z), V(1.1, h, w) * S, bevel=.4), one(SHUT * .8), WOOD, "chest", rough=.6, share=.25)

# ---- a balcony for a belt
def loop(y, r, out, c, share): p = [at(x, y, z) for x, z in ((21 + out, 0), (21 + out, 14), (21 + out, 27), (17 + out, 30 + out), (0, 30 + out), (-17 - out, 30 + out), (-21 - out, 27), (-21 - out, 14), (-21 - out, 0), (-21 - out, -14), (-21 - out, -27), (-17 - out, -30 - out), (0, -30 - out), (17 + out, -30 - out), (21 + out, -27), (21 + out, -14))]; f.add(tube(p, [r * S] * 16, n=10, m=64, closed=True), c, METAL, "chest", rough=.4, metal=.4, share=share)
f.add(box(at(0, 95.0, 0), V(25.4, 1.5, 34) * S, bevel=.4), one(RAIL * 1.1), METAL, "chest", rough=.45, metal=.35, share=.5); loop(83.4, 1.35, 3.4, RAIL, .9); loop(92.2, .8, 3.2, RAIL, .5)
bars = [(24.3, z, 0) for z in np.linspace(-25.5, 25.5, 10)] + [(-24.3, z, 0) for z in np.linspace(-25.5, 25.5, 9)] + [(x, 33.2 * k, 2) for x in np.linspace(-16, 16, 6) for k in (1, -1)]
for x, z, way in bars:
    e = V(1, 0, 0) if way == 0 else V(0, 0, 1); e = e * np.sign(x if way == 0 else z); f.add(tube([at(x, 83.6, z), at(x, 86.4, z) + e * 1.6 * S, at(x, 90, z) + e * -.4 * S, at(x, 94, z)], [.72 * S] * 4, n=6, m=8), RAIL, METAL, "chest", rough=.4, metal=.4, share=.12)
for x, z, c in ((24.4, 25, V(.90, .13, .22)), (24.4, 18.5, V(.95, .62, .06)), (24.4, -19, V(.90, .13, .22)), (24.4, -26, V(.92, .88, .82)), (8, 33.4, V(.95, .62, .06)), (-10, -33.4, V(.90, .13, .22)), (-24.4, 24, V(.92, .88, .82)), (-24.4, -22, V(.90, .13, .22))):
    c0 = at(x, 81.6, z); f.add(turned(c0, [(-2.2 * S, 1.9 * S), (.6 * S, 2.7 * S), (1.2 * S, 2.7 * S)], n=12), V(.50, .17, .07), STONE, "chest", rough=.8, share=.25); f.add(clay([ball(c0 + V(0, 2.6, 0) * S, V(2.6, 1.9, 2.6) * S, n=12)] + [ball(c0 + V(2.0 * np.cos(a), 3.4, 2.0 * np.sin(a)) * S, V(1.7, 1.5, 1.7) * S, n=10) for a in np.arange(5) * 1.2566], voxel=.007, soft=1), lambda P, N, c=c, h=c0[1] + 2.9 * S: np.where((P[:, 1] > h)[:, None], c, V(.10, .30, .06)), CLOTH, "chest", rough=.7, share=.35)

# ---- the roof on four posts: tiles in rows, a chimney that still smokes in the evening
for x in (19, -19):
    for z in (25.5, -25.5): f.add(tube([at(x, 50, z), at(x, 19.2, z)], [1.75 * S] * 2, n=10, m=6), RAIL, METAL, "chest", rough=.4, metal=.35, share=.25); f.add(ball(at(x, 48, z), V(2.4, 1.2, 2.4) * S, n=12), RAIL, METAL, "chest", rough=.4, metal=.35, share=.15)
TILT = np.degrees(np.arctan2(20.6, 37.0))
for k in (1, -1):
    M = rot((1, 0, 0), TILT * k); mid = at(-4, 14.4, 18.8 * k); up = M @ V(0, 1, 0); down = M @ V(0, 0, 1) * k
    def tiles(P, N, mid=mid, up=up, down=down):
        """Half-round tiles: ridges running down the slope, each row lying on the next."""
        q = P - mid; top = smooth(.2, .7, N @ up); x = q[:, 0] / S; d = (q @ down) / S + 21; n = x / 4.35; step = (d / 8.6) % 1; return P + np.outer(top * (1.5 * np.abs(np.cos(np.pi * n)) ** .8 - .5 + 1.0 * step) * S, up)
    def baked(P, N, mid=mid, down=down): q = P - mid; i = np.round(q[:, 0] / S / 4.35 - .5); j = np.floor(((q @ down) / S + 21) / 8.6); r = np.sin(i * 12.9898 + j * 78.233 + k) * 43758.5; r = r - np.floor(r); return TILE * (.78 + .5 * r)[:, None] * (1 - .25 * smooth(.75, 1, (((q @ down) / S + 21) / 8.6) % 1))[:, None]
    f.add(clay([box(mid, V(26.0, 2.3, 21.8) * S, M, bevel=.3)], voxel=.0085, soft=1, shape=tiles), baked, STONE, "chest", rough=.75, share=2.4)
f.add(tube([at(-29.6, 3.4, 0), at(-4, 3.1, 0), at(21.6, 3.4, 0)], [2.3 * S] * 3, n=12, m=20, around=lambda k, a: 1 + .10 * np.sign(np.sin(k * 40)) * np.ones_like(a)), TILE * .85, STONE, "chest", rough=.75, share=.5)
f.add(box(at(-4, 7.6, -16.6), V(3.4, 8, 3.4) * S, bevel=.12), lambda P, N: V(.42, .12, .06) * (1 - .35 * (np.abs(np.sin(P[:, 1] / S * 1.45)) < .16))[:, None], STONE, "chest", rough=.85, share=.5); f.add(box(at(-4, .2, -16.6), V(4.8, 1.5, 4.8) * S, bevel=.3), one(WHITE * .95), STONE, "chest", rough=.7, share=.3)

# ---- the man: a head that has counted all the pieces, twice
def face(P, N): red = np.exp(-((P[:, 1] - at(0, 36, 0)[1]) / .035) ** 2) * smooth(.02, .12, P[:, 0]) * .5; return SKIN_ * (1 + .06 * noise(P, 8, 2)[:, None]) * (1 + red[:, None] * V(.45, -.05, -.10))
SK = [(15.6, -4, 3, 3), (17.4, -8.6, 7.2, 9.0), (22, -11.8, 10.6, 12.4), (29, -12.6, 11.6, 13.0), (35, -12.2, 12.0, 13.0), (41, -10.4, 11.4, 11.6), (46, -8, 9.4, 9.4), (50.5, -5.4, 6, 6.4), (55, -6, 5, 6.6)]
f.add(clay([tower([((116 - y) * S, b * S, fr * S, w * S) for y, b, fr, w in SK], 2.1)] + [ball(at(-.4, 33.4, 14.0 * k), V(1.8, 5.2, 3.6) * S, rot((0, 1, 0), 24 * k), n=20) for k in (1, -1)] + [ball(at(8.8, 35.4, 6.6 * k), V(2.8, 3.0, 3.6) * S, n=20) for k in (1, -1)] + [ball(at(15.4, 35.0, 0), V(4.4, 3.9, 4.3) * S, n=24), tube([at(11.2, 27.6, 0), at(14.0, 32, 0)], np.array([2.4, 3.2]) * S, n=16, m=10)], voxel=.0075, soft=4), face, SKIN, "head", rough=.5, share=1.7)
for k in (1, -1): f.add(ball(at(.8, 33.6, 15.2 * k), V(.9, 2.6, 1.3) * S, rot((0, 1, 0), 24 * k), n=12), SKIN_ * .62, SKIN, "head", rough=.6, share=.25)
for k in (1, -1):
    n = V(1, -.03, .20 * k); n /= np.linalg.norm(n); e = at(11.0, 28.8, 5.7 * k); f.eye(e, 3.7 * S, n, (.20, .10, .04), wide=1.25)
    for lo, hi, ang, tone in ((38, 80, 10, 1.0), (56, 80, 192, .92)):          # upper lid half down, lower lid a little up
        ln = rot((1, 0, 0), -9 * k) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); f.add(turned(e, [(np.cos(q) * 4.25 * S, np.sin(q) * 4.25 * S) for q in a] + [(np.cos(a[-1]) * 3.6 * S, 3.8 * S)], np.stack([u, ln, np.cross(u, ln)], 1), 28), SKIN_ * tone * .92, SKIN, "head", rough=.5, share=.45)
    def hairs(P, N, k=k): return P + N * (.0045 * np.sin(P[:, 2] * 210 + P[:, 1] * 120 * k))[:, None]
    f.add(clay([tube([at(12.0, 23.6, 2.0 * k), at(12.6, 20.6, 6.0 * k), at(10.4, 21.4, 10.2 * k), at(7.6, 24.6, 12.8 * k)], np.array([1.2, 2.3, 2.2, 1.0]) * S, n=14, m=24)], voxel=.006, soft=1, shape=hairs), WHITE, HAIR, "head", rough=.8, share=.6)
    def combed(P, N, k=k): return P + N * (.0055 * np.sin((P[:, 1] * 1.0 + np.abs(P[:, 2]) * .9) * 165))[:, None]
    f.add(clay([tube([at(14.6, 38.6, 0), at(14.8, 40.2, 5 * k), at(12.4, 43.8, 11.4 * k), at(8.6, 48.2, 17.0 * k), at(7.6, 46.6, 19.4 * k)], np.array([3.0, 4.1, 3.7, 2.2, .7]) * S, n=20, m=34)], voxel=.007, soft=2, shape=combed), WHITE, HAIR, "head", rough=.75, share=1.0)
f.add(clay([tube([at(-1, 38, 12.6), at(-8.6, 40.6, 10.0), at(-12.4, 42, 0), at(-8.6, 40.6, -10.0), at(-1, 38, -12.6)], np.array([1.8, 2.9, 3.2, 2.9, 1.8]) * S, n=16, m=40)], voxel=.0065, soft=1, shape=lambda P, N: P + N * (.005 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 44))[:, None]), WHITE, HAIR, "head", rough=.8, share=.8)
f.add(tube([at(9 * np.cos(a) - 1, 49.6 + 1.2 * np.cos(a), 10 * np.sin(a)) for a in np.arange(14) * 2 * np.pi / 14], [2.0 * S] * 14, n=12, m=40, closed=True), one(V(.72, .10, .07), .14, 12), CLOTH, "chest", rough=.8, share=.5)          # a red neckerchief, against the draught

# ---- arms like stovepipes, hands that hold a spanner
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c = np.cross(d, u); c = c if c[2] * z < 0 else -c; h = w + d * 4.6 * S; R = lambda r: np.array(r) * S
    f.add(clay([tube([a_ + V(0, .035, -.05 * z), a_, (a_ + e) / 2, e], R([6.6, 7.6, 6.9, 6.2]), n=26, m=20)], voxel=.0085, soft=2), iron(.98, .24, 50 + z), METAL, "arm_" + q, rough=.42, metal=.3, share=.7, moves=True)
    f.add(tube([e, e + d * 5 * S, w - d * 1.0 * S], R([6.0, 5.8, 5.2]), n=26, m=12), iron(1.05, .24, 54 + z), METAL, "fore_" + q, rough=.42, metal=.3, share=.6, moves=True)
    dd = (e - a_) / np.linalg.norm(e - a_)
    for p, ax, r, b in ((a_ + dd * 1.5 * S, dd, 7.2, "arm_"), (e - dd * 1.6 * S, dd, 6.6, "arm_"), (e + d * 1.8 * S, d, 6.5, "fore_"), (w - d * 1.6 * S, d, 5.9, "fore_")):          # joints where one pipe goes into the next
        s1 = np.cross(ax, V(1, 0, 0)); s1 /= np.linalg.norm(s1); s2 = np.cross(ax, s1); f.add(tube([p + (np.cos(t) * s1 + np.sin(t) * s2) * r * S for t in np.arange(16) * 2 * np.pi / 16], [.95 * S] * 16, n=8, m=32, closed=True), IRON * .8, METAL, b + q, rough=.4, metal=.35, share=.3, moves=True)
    for t in (.32, .62): f.add(ball(a_ + (e - a_) * t - c * 6.5 * S, 1.1 * S * V(1, 1, 1), n=8), STEEL_, METAL, "arm_" + q, rough=.3, metal=.5, share=.12, moves=True)
    fist = [tube([w - d * 2 * S, w + d * 2 * S], R([3.8, 4.2]), n=18, m=8), ball(h, R((4.9, 4.9, 3.5)), np.stack([u, d, c], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * 1.0 + u * 2.5 * o_) * S, h + (d * 6.2 * l_ + u * 2.6 * o_ - c * .3) * S, h + (d * 9.2 * l_ + u * 2.5 * o_ + c * 2.4) * S, h + (d * 8.0 * l_ + u * 2.4 * o_ + c * 5.6) * S], R([1.5, 1.62, 1.5, 1.2]), n=12, m=20))
    fist.append(tube([h + (u * 3.4 - d * 2.2 + c * 1.2) * S, h + (u * 6.2 + d * 1.0 + c * 3.4) * S, h + (u * 4.8 + d * 4.6 + c * 5.4) * S], R([1.9, 1.8, 1.4]), n=12, m=16)); f.add(clay(fist, voxel=.0058, soft=2), lambda P, N: SKIN_ * 1.02 * (1 + .07 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.55, share=1.2, shade=.6, moves=True)

# ---- short legs, blue trousers, yellow rubber boots: the river comes every year
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 11 * z + dz)
    f.add(clay([tube([X(-1, 86), X(-1, 94), X(-1, 102)], np.array([6.4, 5.8, 5.4]) * S, n=22, m=12)], voxel=.0085, soft=2, shape=lambda P, N: P + N * (.004 * np.sin(P[:, 1] * 150 + P[:, 2] * 30))[:, None]), one(V(.07, .12, .30)), CLOTH, lambda P, q=q: {"leg_" + q: 1 - smooth(at(0, 98, 0)[1], at(0, 101, 0)[1], P[:, 1]), "shin_" + q: smooth(at(0, 98, 0)[1], at(0, 101, 0)[1], P[:, 1])}, rough=.85, share=.5, shade=.7)
    def boot(P, q=q): t = smooth(at(0, 107, 0)[1], at(0, 110.4, 0)[1], P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    sole = lambda P, N: np.where((P[:, 1] < at(0, 113.6, 0)[1])[:, None], V(.34, .17, .02), BOOT * (1 + .04 * noise(P, 9, 1)[:, None]))
    flat = lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .002), P[:, 2]], 1); f.add(clay([tube([X(-1, 99.6), X(-1, 106), X(-1, 111)], np.array([8.0, 7.2, 7.8]) * S, n=26, m=14), ball(X(5.6, 112.0), V(9.0, 5.1, 7.9) * S, n=28), box(X(2.4, 114.6), V(11.0, 1.3, 7.8) * S, bevel=.5)], voxel=.0085, soft=4, shape=flat), sole, LEATHER, boot, rough=.22, share=1.0, shade=.7)
    f.add(tube([X(-1 + 7.3 * np.cos(t), 99.8, 7.3 * np.sin(t)) for t in np.arange(14) * 2 * np.pi / 14], [1.15 * S] * 14, n=8, m=32, closed=True), BOOT * .8, LEATHER, "shin_" + q, rough=.25, share=.35, shade=.6)

if not BARE:
    p = J["prop"]; o = p + V(0, .60, 0)              # the long spanner, size twelve
    f.add(clay([tube([p + V(0, -.36, 0), p, p + V(0, .50, 0)], [.036, .029, .034], n=18, m=20), ball(o, V(.036, .115, .12), n=26), *[tube([o + V(0, .03, .075 * k), o + V(0, .14, .125 * k), o + V(0, .235, .088 * k)], [.050, .046, .026], n=16, m=16) for k in (1, -1)]], voxel=.0075, soft=2, shape=lambda P, N: np.stack([np.clip(P[:, 0], p[0] - .034, p[0] + .034), P[:, 1], P[:, 2]], 1)), lambda P, N: STEEL_ * (1 + .08 * noise(P, 14, 5)[:, None]), METAL, "prop", rough=.3, metal=.55, share=1.0, moves=True)
    c = J["prop_l"] + V(.085, .10, -.10); w_, h_ = .235, .50          # the front door, with its number. He holds it by the inside handle
    f.add(box(c, V(.026, h_, w_), bevel=.35), one(SHUT * .85), WOOD, "prop_l", rough=.5, share=.5, moves=True)
    for y, hh in ((.235, .205), (-.235, .205)): f.add(box(c + V(.022, y, 0), V(.014, hh, w_ - .052), bevel=.6), one(SHUT * 1.35), WOOD, "prop_l", rough=.45, share=.4, moves=True); f.add(box(c + V(-.022, y, 0), V(.012, hh, w_ - .052), bevel=.6), one(SHUT * 1.2), WOOD, "prop_l", rough=.5, share=.3, moves=True)
    Q = rot((0, 0, 1), -90); f.add(turned(c + V(.036, .26, 0), [(-.006, .088), (.006, .092), (.012, .080)], Q, 32), WHITE, STONE, "prop_l", rough=.25, share=.5, moves=True)
    for y, z, h, w in ((.26, 0, .058, .0105), (.205, 0, .010, .030), (.302, .012, .010, .018)): f.add(box(c + V(.050, y, z), V(.005, h, w), bevel=.3), V(.02, .035, .10), STONE, "prop_l", rough=.4, share=.2, moves=True)
    for x in (.048, -.044): f.add(ball(c + V(x, -.01, .185), V(.024, .026, .026), n=16), GOLD_, METAL, "prop_l", rough=.25, metal=.8, share=.3, moves=True)
print("built eusebio", f.build(os.path.join(ARGS[0], "eusebio.bin")), flush=True)

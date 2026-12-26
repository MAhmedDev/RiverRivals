"""Tonton Contrebasse, self-taught, self-built (Kinshasa). Measured off review/reference/tonton.   tools/build_models.sh sculpted tonton
blender -b --factory-startup --python-exit-code 1 --python tools/blender/tonton.py -- <folder> [bare]      bare: without the bass and its bow, for measuring"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.80 / 111.0
at = lambda x, y, z: V(x * S, (116.6 - y) * S, z * S)  # forward from his middle, height in the drawing, to his right
Y = lambda y: (116.6 - y) * S
SKIN_, LIP, COAT, WHITE, CLOUD, RED, BLUE, INK = V(.37, .205, .125), V(.36, .16, .125), V(.062, .072, .200), V(.86, .83, .80), V(.80, .80, .86), V(.80, .055, .035), V(.035, .36, .72), V(.03, .015, .03)
WOOD, DARK, STEEL, BRASS, CREAM = V(.47, .29, .125), V(.105, .040, .026), V(.55, .60, .72), V(.86, .56, .10), V(.92, .76, .44)

J = dict(root=V(0, 0, 0), hips=at(0, 76, 0), spine=at(0, 67, 0), chest=at(0, 57, 0), neck=at(0, 48, 0), head=at(.6, 43.6, 0), skirt_f=at(8, 72, 0), skirt_b=at(-8, 72, 0), cape1=at(-12.4, 68, 0), cape2=at(-15.4, 82, 0), cape3=at(-17, 95, 0), hair=at(0, 12, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 52.4, 13.2 * z), "fore_" + q: at(-1.6, 64, 20.4 * z), "hand_" + q: at(.4, 77.6, 28 * z), "leg_" + q: at(0, 78, 7 * z), "shin_" + q: at(.4, 91, 7 * z), "foot_" + q: at(-.6, 108, 7 * z)})
J["prop"] = at(1.8, 83, 29.8); J["bass"] = V(.22, 0, -.46); J["wheel"] = V(.22, .086, -.46)
f = Figure(J, extra=dict(bass="root", wheel="bass"))
def cloth_of(c, k=.05, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])
def trunk(P): a = smooth(Y(66), Y(57), P[:, 1]); b = smooth(Y(68), Y(76), P[:, 1]) * (1 - a); return {"chest": a, "hips": b, "spine": 1 - a - b}

# ---- the coat: it belonged to a taller man
BODY = [(45.4, -4.4, 4.4, 5.6), (47, -7.0, 6.4, 10.6), (50, -8.8, 8.0, 13.6), (54, -9.6, 9.2, 14.2), (59, -9.6, 9.8, 13.3), (65, -8.8, 10.0, 12.2), (70, -8.8, 10.0, 12.6), (75, -9.2, 9.6, 13.0), (78.4, -8.6, 8.8, 12.4), (79.4, -7.8, 8.0, 11.4)]
B = spline([(Y(y), b, fr, w) for y, b, fr, w in BODY], 200); PW = 2.15
def front(y, z, off): b, fr, w = (np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** PW) ** (1 / PW) + off, y, z)
def behind(y, z, off): b, fr, w = (np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)); m = (fr + b) / 2; return at(m - (m - b) * max(0, 1 - abs(z / w) ** PW) ** (1 / PW) - off, y, z)
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BODY], PW)], voxel=.0074, soft=3), cloth_of(COAT), CLOTH, trunk, rough=.62, share=1.7)
def plate(lo, hi, ys, off, thick, side=1, n=5, puff=0.0, where=front):
    """A flat piece lying on him: from lo(y) to hi(y) across, off above the coat."""
    R = []
    for y in ys: a, b = lo(y), hi(y); ks = np.linspace(0, 1, n); R.append([where(y, side * (a + (b - a) * k), off + puff * np.sin(np.pi * k)) for k in ks] + [where(y, side * (a + (b - a) * k), off - thick) for k in ks[::-1]])
    return grid(R)
I = lambda xs, vs: (lambda y: np.interp(y, xs, vs))
half = I([46, 50, 58, 66, 74, 78, 80.4], [4.4, 6.0, 8.0, 7.6, 6.6, 4.2, .6]); f.add(plate(lambda y: -half(y), half, np.linspace(46.2, 80.2, 24), .55, 1.4, n=13), cloth_of(WHITE, .02), CLOTH, trunk, rough=.6, share=.8)          # the shirt front, starched
for k in (1, -1):
    f.add(plate(I([47, 58, 72, 78.4], [6.6, 7.4, 5.2, 8.6]), I([47, 58, 72, 78.4], [9.6, 12.4, 11.8, 12.0]), np.linspace(47.2, 78.4, 20), 1.0, 1.8, k, 7, .5), cloth_of(COAT * 1.05), CLOTH, trunk, rough=.6, share=.6)          # the coat stands open
    f.add(plate(I([46, 57, 67], [5.0, 6.4, 6.6]), I([46, 50, 57, 67], [8.6, 10.6, 11.2, 7.0]), np.linspace(46, 67, 16), 2.0, 1.4, k, 6, .25), COAT * V(1.9, 1.8, 1.5), CLOTH, trunk, rough=.28, share=.5)          # silk lapels
    f.add(ball(behind(72.4, 4.6 * k, .3), V(.8, 1.3, 1.3) * S, n=14), BRASS, METAL, "hips", rough=.25, metal=.5, share=.45)
frame = lambda n: (lambda n, u: np.stack([u / np.linalg.norm(u), n, np.cross(u / np.linalg.norm(u), n)], 1))(n / np.linalg.norm(n), np.cross(V(0, 1, 0), n / np.linalg.norm(n)))
for y in (59, 65.4, 71.8): f.add(ball(front(y, 0, .8), V(.8, 1.25, 1.25) * S, n=14), COAT * 1.2, LEATHER, trunk, rough=.15, share=.45)
def tails(P): a, b = smooth(Y(70), Y(80), P[:, 1]), smooth(Y(83), Y(93), P[:, 1]); h = smooth(Y(70), Y(66), P[:, 1]); return {"hips": h, "cape1": (1 - h) * (1 - a), "cape2": (1 - h) * a * (1 - b), "cape3": (1 - h) * a * b}
for k in (1, -1):                                    # two tails, and the wind knows about them
    R = []
    for y, a, b, x in ((66, .3, 11.6, -8.4), (70, .3, 13.8, -11.0), (76, .6, 15.8, -13.4), (83, 1.2, 16.8, -15.4), (90, 2.4, 15.8, -16.8), (95, 4.6, 13.0, -17.4), (97.6, 6.6, 10.4, -17.5)):
        ks = np.linspace(0, 1, 8); arch = lambda q: 4.6 * q ** 2.2; R.append([at(x + arch(q) + .0, y, k * (a + (b - a) * q)) for q in ks] + [at(x + arch(q) + 1.7, y, k * (a + (b - a) * q)) for q in ks[::-1]])
    f.add(clay([grid([[V(*p) for p in spline(r, 26)] for r in np.transpose(np.array([spline(np.array([r[i] for r in R]), 30) for i in range(16)]), (1, 0, 2))])], voxel=.0062, soft=2), cloth_of(COAT), CLOTH, tails, rough=.62, share=.6)
f.add(tube([at(0, 50, 0), at(.6, 46, 0), at(1, 39, 0)], np.array([5.2, 4.5, 4.4]) * S, n=24, m=14), SKIN_ * .92, SKIN, "neck", rough=.5, share=.3)
f.add(tube([at(.4 + 5.6 * np.cos(t), 46.6 + 1.2 * np.cos(t), 6.2 * np.sin(t)) for t in np.arange(20) * 2 * np.pi / 20], [1.35 * S] * 20, n=12, m=44, closed=True), WHITE, CLOTH, "neck", rough=.6, share=.35)
bx = V(8.4, 50.4, 0)
f.add(clay([q for k in (1, -1) for q in (grid([[at(bx[0] + d * dp, 50.2 + yy * h, k * w) for d, yy in ((1, 0), (.8, -.8), (0, -1), (-.8, -.8), (-1, 0), (-.8, .8), (0, 1), (.8, .8))] for w, h, dp in ((0, 1.2, 1.2), (1.6, 1.6, 1.4), (4.4, 3.4, 1.5), (7.6, 4.5, 1.4), (8.8, 4.3, 1.0), (9.2, 3.6, .5))]),)], voxel=.0050, soft=2), cloth_of(RED), CLOTH, "chest", rough=.45, share=.5)
f.add(ball(at(bx[0] + .9, 50.2, 0), V(1.7, 2.3, 2.1) * S, n=20), RED * .85, CLOTH, "chest", rough=.45, share=.2)

# ---- a face with the eyes shut: he is listening for the B flat
def face(P, N): r = np.exp(-((P[:, 1] - Y(35)) / .024) ** 2) * np.exp(-((np.abs(P[:, 2]) - 7.4 * S) / .034) ** 2) * smooth(.05, .13, P[:, 0]) * .30; c = SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]); return c * (1 + r[:, None] * V(.5, .05, .05))
SK = [(13, -7, 6, 8), (17, -10.4, 9.4, 11.4), (22, -12.6, 11.4, 12.8), (28, -13.0, 12.1, 13.1), (33, -11.8, 12.0, 12.4), (37.6, -8.0, 11.3, 10.6), (41.6, -3.4, 10.2, 7.8), (44.4, .4, 8.6, 5.0), (45.8, 2.8, 6.6, 2.4)]
nose = [tube([at(10.8, 27.4, 0), at(13.6, 31.6, 0), at(14.9, 34.6, 0)], np.array([1.5, 2.0, 2.6]) * S, n=16, m=12)] + [ball(at(12.8, 35.2, 2.4 * k), V(1.9, 1.6, 1.7) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.1)] + [ball(at(-1.0, 30.6, 13.2 * k), V(1.8, 4.5, 3.1) * S, rot((0, 1, 0), 26 * k), n=20) for k in (1, -1)] + [ball(at(7.6, 34.2, 7.2 * k), V(2.2, 2.5, 3.7) * S, n=18) for k in (1, -1)] + [ball(at(9.0, 29.2, 6.0 * k), V(2.9, 3.0, 3.8) * S, n=18) for k in (1, -1)] + nose, voxel=.0064, soft=3), face, SKIN, "head", rough=.46, share=1.8)
def on_face(y, z, off=0.0): w, fr, b = (np.interp(y, [r[0] for r in SK], [r[i] for r in SK]) for i in (3, 2, 1)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.1) ** (1 / 2.1) + off, y, z)
for k in (1, -1):
    lash = [at(9.0 + 3.05 * np.cos(t) * .97, 29.4 + 1.5 * np.cos(t) - .2, (6.0 + 3.7 * np.sin(t)) * k) for t in np.linspace(-1.25, 1.25, 11)]; f.add(tube(lash, np.interp(np.linspace(-1, 1, 11), [-1, 0, 1], [.14, .46, .14]) * S, n=8, m=24), INK, HAIR, "head", rough=.7, share=.3)
    g = at(13.5, 29.2, 6.2 * k); gz = rot((0, 1, 0), -12 * k); f.add(tube([g + gz @ (V(0, 5.0 * np.cos(t), 5.4 * np.sin(t)) * S) for t in np.arange(24) * 2 * np.pi / 24], [.52 * S] * 24, n=10, m=52, closed=True), CREAM, LEATHER, "head", rough=.15, share=.5)
    f.add(tube([g + gz @ (V(-.1, .8, 5.4 * k) * S), at(7.6, 28.4, 13.5 * k), at(-.4, 28.0, 14.2 * k)], np.array([.45, .42, .4]) * S, n=8, m=16), CREAM, LEATHER, "head", rough=.15, share=.2)
    f.add(clay([tube([on_face(23.8, 2.2 * k, .9), on_face(21.6, 6.0 * k, 1.5), on_face(24.0, 11.4 * k, .8)], np.array([1.0, 1.55, .6]) * S, n=12, m=18), ball(on_face(22.0, 6.8 * k, 1.4), V(1.3, 1.4, 2.4) * S, n=14)], voxel=.0050, soft=1), CLOUD, HAIR, "head", rough=.8, share=.4)          # eyebrows with weather in them
    f.add(clay([tube([on_face(38.3, .2 * k, 1.5), on_face(38.0, 3.2 * k, 1.9), on_face(39.4, 6.4 * k, 1.3), on_face(40.6, 8.6 * k, .5)], np.array([1.5, 1.85, 1.35, .4]) * S, n=14, m=22)], voxel=.0050, soft=1), CLOUD, HAIR, "head", rough=.8, share=.5)
f.add(tube([at(14.3, 28.2, 1.3), at(14.8, 27.6, 0), at(14.3, 28.2, -1.3)], [.45 * S] * 3, n=8, m=10), CREAM, LEATHER, "head", rough=.15, share=.15)
zs = np.linspace(-1, 1, 21); f.add(tube([on_face(41.7 + .9 * (1 - t * t), t * 4.0, .12) for t in zs], np.interp(np.abs(zs), [0, .8, 1], [.36, .30, .14]) * S, n=8, m=32), V(.10, .02, .02), SKIN, "head", rough=.6, share=.25); f.add(tube([on_face(42.5 + .9 * (1 - t * t), t * 3.1, .1) for t in zs], np.interp(np.abs(zs), [0, .7, 1], [.62, .48, .1]) * S, n=12, m=40), LIP, SKIN, "head", rough=.5, share=.5)
RN = np.random.default_rng(5); puffs = []            # the cloud
for i in range(74):
    a = i * 2.39996; h = 1 - 1.62 * (i + .5) / 74; r = np.sqrt(1 - h * h); d = V(r * np.cos(a), h, r * np.sin(a)); p = V(-1.4, 24.4, 0) + V(12.2, -14.0, 13.4) * V(d[0], d[1], d[2])
    if d[0] > .30 and p[1] > 17.8 or p[1] > 38 or (d[0] > -.12 and p[1] > 26.4): continue
    puffs.append(ball(at(*p), V(1, 1, 1) * RN.uniform(4.9, 6.2) * S, n=14))
puffs += [ball(at(9.0 - abs(z) * .16, 17.6 + abs(z) * .16, z), V(3.4, 3.2, 3.7) * S, n=16) for z in (-9.0, -3.1, 3.1, 9.0)]
f.add(clay(puffs + [ball(at(-1.4, 23.6, 0), V(12.0, 12.0, 13.2) * S, n=30)], voxel=.0078, soft=1), lambda P, N: CLOUD * (1 + .05 * noise(P, 9, 2)[:, None]) * (1 - .28 * smooth(.1, -.9, N[:, 1])[:, None]), HAIR, "head", rough=.85, share=1.9)

# ---- sleeves, cuffs, and the hands of somebody who has built his own instrument
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 4.0 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .17); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .006, -.05 * z), a_, (a_ + e) / 2, e, (e + w) / 2, w - d * 2.0 * S], R_([4.8, 6.0, 5.7, 5.3, 5.0, 5.0]), n=26, m=44)], voxel=.0066, soft=2, shape=lambda P, N, e=e: P + N * (.0040 * np.sin((P - e) @ V(.2, 1, .3 * z) * 130) * np.exp(-(np.linalg.norm(P - e, axis=1) / .070) ** 2))[:, None]), cloth_of(COAT), CLOTH, arm, rough=.62, share=1.0, shade=.6, moves=True)
    fr_ = np.stack([u, d, np.cross(u, d)], 1)
    f.add(turned(w, [(x * S, r * S) for x, r in ((-3.4, 4.2), (-3.0, 5.4), (1.0, 5.3), (1.4, 4.8), (1.0, 3.6))], fr_, 32), WHITE, CLOTH, "fore_" + q, rough=.6, share=.4, moves=True)
    fist = [tube([w - d * 1.4 * S, w + d * 1.6 * S], R_([3.0, 3.4]), n=18, m=8), ball(h, R_((4.1, 4.2, 2.9)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .86), (-.5, 1.0), (.5, 1.0), (1.5, .88)):
        fist.append(tube([h + (d * 1.0 + u * 2.15 * o_) * S, h + (d * 5.4 * l_ + u * 2.2 * o_ - c_ * .2) * S, h + (d * 7.2 * l_ + u * 2.1 * o_ + c_ * 2.4) * S, h + (d * 5.0 * l_ + u * 2.05 * o_ + c_ * 4.3) * S], R_([1.32, 1.45, 1.30, 1.05]), n=12, m=20))
    fist.append(tube([h + (u * 2.8 - d * 1.8 + c_ * 1.0) * S, h + (u * 4.8 + d * 1.6 + c_ * 2.8) * S, h + (u * 2.6 + d * 4.4 + c_ * 4.6) * S], R_([1.65, 1.55, 1.2]), n=12, m=16)); f.add(clay(fist, voxel=.0050, soft=2), lambda P, N: SKIN_ * 1.05 * (1 + .06 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.5, share=.9, shade=.6, moves=True)

# ---- trousers pressed, shoes polished, socks: two
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 7 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(87), Y(94.5), P[:, 1]), "shin_" + q: smooth(Y(87), Y(94.5), P[:, 1])}
    f.add(clay([tube([X(0, 74, -.8), X(.3, 82), X(.4, 89), X(-.4, 93), X(-.6, 97.4)], np.array([6.9, 6.8, 6.1, 5.8, 6.1]) * S, n=26, m=34)], voxel=.0066, soft=2, shape=lambda P, N, z=z: P + V(1, 0, 0) * (.010 * np.exp(-((P[:, 2] - 7 * z * S) / .010) ** 2) * (N[:, 0] > .3))[:, None]), cloth_of(COAT * .92), CLOTH, leg, rough=.62, share=.8, shade=.7)
    f.add(tube([X(-.6, 95), X(-.8, 108.6)], np.array([4.6, 4.8]) * S, n=22, m=8), cloth_of(RED if q == "r" else BLUE), CLOTH, "shin_" + q, rough=.7, share=.3, shade=.7)
    flat = lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .012), P[:, 2]], 1)
    f.add(clay([tube([X(-1.2, 106.8), X(-1.0, 109.6)], np.array([5.2, 6.1]) * S, n=20, m=8), grid([[X(x, y0 + (y1 - y0) * (.5 - .5 * np.cos(t)), w * np.sin(t)) for t in np.arange(20) * np.pi / 10] for x, y0, y1, w in ((-9.4, 111.4, 115.6, 1.6), (-8.4, 108.6, 116.6, 4.8), (-5, 106.6, 116.6, 6.4), (0, 106.2, 116.6, 6.6), (5, 107.6, 116.6, 6.8), (10, 109.4, 116.6, 6.8), (14.4, 111.0, 116.6, 5.8), (17.2, 112.6, 116.4, 3.8), (18.4, 113.8, 115.8, 1.4))])], voxel=.0060, soft=3, shape=flat), V(.030, .028, .055), LEATHER, "foot_" + q, rough=.10, share=1.0, shade=.7)
    for i, y in enumerate((107.6, 109.0)): f.add(tube([X(4.0 + i * 2.6, y - .4, -2.4), X(5.0 + i * 2.6, y - .9, 0), X(4.0 + i * 2.6, y - .4, 2.4)], [.42 * S] * 3, n=8, m=10), V(.12, .11, .18), CLOTH, "foot_" + q, rough=.6, share=.1, shade=.7)

if not BARE:                                         # his front door. It is in B flat
    o = J["bass"]; b = lambda x, y, z: o + V(x, y, z)
    W_ = spline(np.array([(.150, .045), (.162, .150), (.19, .228), (.25, .274), (.33, .288), (.42, .272), (.49, .228), (.55, .186), (.61, .168), (.67, .176), (.74, .204), (.81, .210), (.87, .186), (.915, .130), (.932, .045)]), 90); wide = lambda y: np.interp(y, W_[:, 0], W_[:, 1]); deep = lambda y: .082 * min(1.0, .45 + wide(y) * 4)
    f.add(clay([(lambda T: (T[0] + o, T[1]))(tower([(y, -deep(y), deep(y), wide(y)) for y in W_[:, 0]], 7))], voxel=.0085, soft=2), lambda P, N: WOOD * (1 + .10 * np.sin(P[:, 2] * 95 + 5 * noise(P * V(1, .25, 1), 5, 2)) + .05 * noise(P, 6, 2))[:, None] * (1 - .35 * smooth(.42, .12, P[:, 1])[:, None]), LEATHER, "bass", rough=.55, share=2.2)
    for k, c, y0, y1 in ((-1, BLUE * V(1.6, .9, 1.0), .215, .545), (1, V(.95, .60, .05), .215, .56)):          # the parts he ran out of door for
        R = []
        for y in np.linspace(y0, y1, 14):
            w, e_ = wide(y), .006; q = np.sin(np.pi * (y - y0) / (y1 - y0)) ** .6; zi = w * (1 - .46 * q) - .004; R.append([b(sx * (deep(y) + e_), y, k * zz) if ed else b(sx * (deep(y) + e_) * .82, y, k * (w + e_)) for sx, zz, ed in ((1, zi, 1), (1, (zi + w) / 2, 1), (1, w * .965, 1), (1, 0, 0), (-1, 0, 0), (-1, w * .965, 1), (-1, (zi + w) / 2, 1), (-1, zi, 1))])
        f.add(grid(R), c, LEATHER, "bass", rough=.3, share=.6)
    for y, z in ((.86, .115), (.86, -.115), (.625, .125), (.625, -.125), (.185, .11), (.185, -.11), (.185, 0)): f.add(ball(b(deep(y) + .002, y, z), V(.009, .015, .015), n=12), CREAM, METAL, "bass", rough=.3, metal=.3, share=.25)
    for k in (1, -1): f.add(tube([b(.090, .555, .070 * k), b(.090, .520, .092 * k), b(.090, .46, .076 * k), b(.090, .40, .062 * k), b(.090, .355, .084 * k)], np.array([.010, .007, .008, .007, .010]), n=8, m=20), INK, CLOTH, "bass", rough=.9, share=.14)
    f.add(turned(b(.084, .335, .205), [(0, .024), (.006, .024), (.010, .011), (.026, .011), (.032, .022), (.046, .025), (.056, .016), (.058, .001)], frame(V(1, 0, 0)), 22), BRASS, METAL, "bass", rough=.2, metal=.5, share=.3)          # still opens
    f.add(box(b(-.088, .50, 0), V(.008, .026, .090), bevel=.4), BRASS, METAL, "bass", rough=.25, metal=.5, share=.12); f.add(box(b(-.095, .50, 0), V(.005, .010, .066), bevel=.4), INK, CLOTH, "bass", rough=.9, share=.08)          # LETTERS
    f.add(grid([[b(x, y, z) for x, z in ((.060, -w), (.098, -w), (.108, -w * .5), (.110, 0), (.108, w * .5), (.098, w), (.060, w))] for y, w in ((.565, .040), (.57, .042), (.93, .036), (1.30, .030), (1.56, .026))]), DARK, LEATHER, "bass", rough=.3, share=.4)          # fingerboard
    f.add(tube([b(.052, .90, 0), b(.058, 1.00, 0), b(.066, 1.30, 0), b(.064, 1.58, 0)], np.array([.050, .034, .029, .027]), n=16, m=18), DARK * 1.2, LEATHER, "bass", rough=.3, share=.4)
    f.add(clay([grid([[b(x, y, z) for x, z in ((.080, -w), (.070 + h_, -w * .92), (.070 + h_, w * .92), (.080, w))] for y, w, h_ in ((.372, .068, .034), (.378, .072, .050), (.400, .072, .054), (.406, .068, .036))])], voxel=.0055, soft=1), CREAM, LEATHER, "bass", rough=.5, share=.25)          # the bridge was a bar of soap for a while
    for i in range(4): f.add(tube([b(.114, 1.575, .016 * (i - 1.5) * .8), b(.127, .392, .030 * (i - 1.5)), b(.088, .27, .022 * (i - 1.5))], np.array([.0032, .0036, .0036]), n=6, m=20), V(.93, .87, .66), METAL, "bass", rough=.3, metal=.2, share=.12)
    f.add(box(b(.092, .262, 0), V(.012, .016, .052), bevel=.4), DARK, LEATHER, "bass", rough=.3, share=.1)
    f.add(clay([box(b(.058, 1.63, 0), V(.034, .075, .030), bevel=.4)], voxel=.0065, soft=1), DARK * 1.2, LEATHER, "bass", rough=.3, share=.2); f.add(turned(b(.052, 1.735, -.040), [(0, .001), (0, .050), (.010, .062), (.070, .062), (.080, .050), (.080, .001)], rot((1, 0, 0), 90), 28), DARK * 1.2, LEATHER, "bass", rough=.25, share=.35)
    for k in (1, -1): f.add(ball(b(.052, 1.735, .042 * k), V(.026, .026, .012), n=16), DARK * 2.4, LEATHER, "bass", rough=.25, share=.15)
    for k, y in ((1, 1.665), (-1, 1.645), (1, 1.610), (-1, 1.590)): f.add(tube([b(.056, y, .020 * k), b(.056, y + .008, .075 * k), b(.056, y + .012, .125 * k)], np.array([.009, .009, .016]), n=10, m=10), STEEL, METAL, "bass", rough=.25, metal=.5, share=.12)
    for k in (1, -1): f.add(tube([b(0, .165, .030 * k), b(0, .086, .034 * k)], [.009, .009], n=10, m=6), STEEL, METAL, "bass", rough=.25, metal=.5, share=.1)
    wh = J["wheel"]; f.add(tube([wh + V(.066 * np.cos(t), .066 * np.sin(t), 0) for t in np.arange(20) * np.pi / 10], [.020] * 20, n=10, m=40, closed=True), V(.045, .043, .07), LEATHER, "wheel", rough=.6, share=.4); f.add(turned(wh - V(0, 0, .036), [(0, .001), (0, .014), (.072, .014), (.072, .001)], rot((1, 0, 0), 90), 14), STEEL, METAL, "wheel", rough=.25, metal=.5, share=.12)
    for a in np.arange(5) * 2 * np.pi / 5: f.add(tube([wh, wh + V(np.cos(a), np.sin(a), 0) * .056], [.006, .005], n=8, m=4), STEEL, METAL, "wheel", rough=.25, metal=.5, share=.06)
    p = J["prop"]; f.add(tube([p + V(0, -.10, 0), p + V(0, .10, 0), p + V(-.012, .34, 0), p + V(0, .60, 0), p + V(-.030, .635, 0)], [.013, .012, .010, .009, .010], n=10, m=26), V(.30, .10, .04), LEATHER, "prop", rough=.3, share=.4, moves=True)
    f.add(box(p + V(-.026, -.04, 0), V(.018, .035, .011), bevel=.4), INK, LEATHER, "prop", rough=.3, share=.1, moves=True); f.add(ball(p + V(0, -.108, 0), V(.015, .015, .015), n=12), BRASS, METAL, "prop", rough=.2, metal=.5, share=.08, moves=True); f.add(tube([p + V(-.042, -.03, 0), p + V(-.038, .30, 0), p + V(-.034, .625, 0)], [.0065] * 3, n=8, m=10), WHITE, HAIR, "prop", rough=.7, share=.15, moves=True)
print("built tonton", f.build(os.path.join(ARGS[0], "tonton.bin")), flush=True)

"""Dieudonné, three colours, never four (Kinshasa). Measured off review/reference/dieudonne.   tools/build_models.sh sculpted dieudonne
blender -b --factory-startup --python-exit-code 1 --python tools/blender/dieudonne.py -- <folder> [bare]      bare: without cane and glove, for measuring"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.86 / 114.6
at = lambda x, y, z: V(x * S, (116.6 - y) * S, z * S)  # forward from his middle, height in the drawing, to his right
Y = lambda y: (116.6 - y) * S
SKIN_, LIP, MUST, VIO, WHITE, INK, HAIR_ = V(.315, .178, .112), V(.35, .165, .118), V(.90, .625, .045), V(.36, .070, .46), V(.86, .83, .80), V(.03, .015, .03), V(.035, .024, .026)

J = dict(root=V(0, 0, 0), hips=at(0, 76, 0), spine=at(0, 67, 0), chest=at(0, 57, 0), neck=at(0, 47, 0), head=at(.6, 42.6, 0), skirt_f=at(8, 72, 0), skirt_b=at(-8, 72, 0), cape1=at(-9, 52, 0), cape2=at(-10, 62, 0), cape3=at(-11, 72, 0), hair=at(0, 12, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 51.4, 13.6 * z), "fore_" + q: at(-1.6, 63, 21 * z), "hand_" + q: at(.4, 76.6, 28.8 * z), "leg_" + q: at(0, 78, 7 * z), "shin_" + q: at(.6, 91.5, 7 * z), "foot_" + q: at(-.6, 108, 7 * z)})
J["prop"] = at(1.8, 82, 30.6)
f = Figure(J)
def cloth_of(c, k=.05, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])
def trunk(P):
    a = smooth(Y(65), Y(56), P[:, 1]); b = smooth(Y(67), Y(75), P[:, 1]) * (1 - a); s = smooth(Y(73), Y(82), P[:, 1]) * b * .8; k = smooth(-.07, .07, P[:, 0])
    return {"chest": a, "hips": b - s, "skirt_f": s * k, "skirt_b": s * (1 - k), "spine": 1 - a - b}

# ---- the jacket: cut by somebody who had seen Paris, or a picture of it
BODY = [(45.0, -4.4, 4.4, 5.6), (46.4, -7.0, 6.4, 10.6), (49, -8.4, 8.0, 13.8), (53, -9.4, 9.2, 14.4), (58, -9.4, 9.6, 12.9), (62, -8.4, 8.8, 11.2), (65.4, -7.8, 8.2, 10.6), (69.6, -8.8, 8.8, 11.9), (75, -10.6, 10.2, 13.8), (80, -12.6, 11.6, 15.2), (83.2, -14.0, 12.6, 16.0), (84.3, -13.2, 11.8, 15.2)]
BODY = [(y, b - .8, fr + .1, w + .7) for y, b, fr, w in BODY]; B = spline([(Y(y), b, fr, w) for y, b, fr, w in BODY], 200); PW = 2.15
def skin(t, y, off=0.0):
    k = np.array([np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)]); c, s = np.cos(t), np.sin(t); q = 2 / PW; p = V(((k[0] + k[1]) / 2 + (k[1] - k[0]) / 2 * np.sign(c) * abs(c) ** q) * S, Y(y), k[2] * np.sign(s) * abs(s) ** q * S)
    n = V(c, np.interp(y, [45, 50, 60, 68, 82], [.9, .4, -.1, .3, .3]), s); n /= np.linalg.norm(n); return p + n * off * S, n
def front(y, z, off): b, fr, w = (np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** PW) ** (1 / PW) + off, y, z)
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BODY], PW)], voxel=.0074, soft=3, shape=lambda P, N: P + N * (.0022 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 7 + P[:, 1] * 30) * smooth(Y(64), Y(80), P[:, 1]))[:, None]), cloth_of(MUST), CLOTH, trunk, rough=.62, share=2.2)
def plate(lo, hi, ys, off, thick, side=1, n=5, puff=0.0):
    """A flat piece on his front: from lo(y) to hi(y) across, off above the jacket."""
    R = []
    for y in ys: a, b = lo(y), hi(y); ks = np.linspace(0, 1, n); R.append([front(y, side * (a + (b - a) * k), off + puff * np.sin(np.pi * k)) for k in ks] + [front(y, side * (a + (b - a) * k), off - thick) for k in ks[::-1]])
    return grid(R)
ys = np.linspace(46.2, 67.4, 20); v = lambda y: np.interp(y, [45, 67.4], [6.4, .12])
f.add(plate(lambda y: -v(y), v, ys, .35, 1.1, n=11), cloth_of(VIO), CLOTH, trunk, rough=.45, share=.7)          # the shirt
for k in (1, -1):                                    # lapels with a notch, sharp enough to open letters
    out = lambda y: np.interp(y, [45.6, 49, 52.4, 53.4, 54.6, 67.6], [8.6, 11.4, 9.4, 8.6, 10.8, .7]); f.add(plate(lambda y: v(y) - .2, out, np.concatenate([np.linspace(45.8, 52.4, 8), [53.4, 54.6], np.linspace(56, 67.6, 12)]), 1.35, 1.6, k, 6, .25), cloth_of(MUST * V(1.10, 1.14, 1.3)), CLOTH, trunk, rough=.55, share=.55)
    f.add(plate(lambda y: 6.4, lambda y: 12.4, np.linspace(75.6, 77.6, 3), .8, 1.0, k), cloth_of(MUST * .72), CLOTH, trunk, rough=.6, share=.2)
    f.add(plate(lambda y: np.interp(y, [45.2, 50.6], [.5, 3.6]), lambda y: np.interp(y, [45.2, 50.6], [6.2, 4.3]), np.linspace(45.2, 50.6, 8), 2.0, 1.2, k, 6, .3), WHITE, CLOTH, "neck", rough=.6, share=.3)          # collar points
frame = lambda n: (lambda n, u: np.stack([u / np.linalg.norm(u), n, np.cross(u / np.linalg.norm(u), n)], 1))(n / np.linalg.norm(n), np.cross(V(0, 1, 0), n / np.linalg.norm(n)))
for y in (69.8, 75.2): f.add(turned(front(y, 0, .1), [(-.4 * S, 1.8 * S), (.7 * S, 1.8 * S), (1.2 * S, 1.3 * S), (.9 * S, .8 * S), (.9 * S, .05 * S)], frame(V(1, .1, 0)), 20), VIO * 1.15, LEATHER, trunk, rough=.15, share=.25)
for a, b, sgn in ((77.4, 84, 1), (66, 84, -1)): f.add(tube([skin(0 if sgn > 0 else np.pi, y, .05)[0] for y in np.linspace(a, b, 8)], [.42 * S] * 8, n=6, m=12), MUST * .40, CLOTH, trunk, rough=.9, share=.15)
f.add(plate(lambda y: 6.8, lambda y: 11.4, np.linspace(57.4, 59.0, 3), .7, 1.0, -1), cloth_of(MUST * .72), CLOTH, "chest", rough=.6, share=.15)
f.add(clay([tube([front(58.2, -z, .3), front(55, -z - .1, 1.0), front(52.0 + dy, -z - dz, .9)], np.array([1.5, 1.5, .35]) * S, n=12, m=12) for z, dy, dz in ((7.9, .6, -.5), (9.8, -.4, .5))], voxel=.005, soft=1), cloth_of(VIO * 1.1), CLOTH, "chest", rough=.4, share=.3)
f.add(tube([at(0, 49, 0), at(.6, 45, 0), at(1, 38, 0)], np.array([5.2, 4.5, 4.4]) * S, n=24, m=14), SKIN_ * .92, SKIN, "neck", rough=.5, share=.3)
f.add(tube([at(.4 + 5.4 * np.cos(t), 45.8 + .8 * np.cos(t), 6.0 * np.sin(t)) for t in np.arange(20) * 2 * np.pi / 20], [1.35 * S] * 20, n=12, m=44, closed=True), WHITE, CLOTH, "neck", rough=.6, share=.4)

# ---- a face that has noticed your shoes
def face(P, N): r = np.exp(-((P[:, 1] - Y(34)) / .024) ** 2) * np.exp(-((np.abs(P[:, 2]) - 7.4 * S) / .034) ** 2) * smooth(.05, .13, P[:, 0]) * .22; h = smooth(.010, -.045, P[:, 0] + .25 * (P[:, 1] - Y(30))) * smooth(Y(37), Y(31), P[:, 1]) * .55; c = SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.5, .05, .05)); return c * (1 - h[:, None]) + HAIR_ * h[:, None]
SK = [(10, -5, 5, 6), (13, -9.0, 7.6, 9.8), (18, -12.0, 10.4, 12.2), (24, -13.4, 11.8, 12.9), (29, -12.9, 12.0, 12.6), (33, -10.8, 11.6, 11.7), (37, -7.0, 11.0, 9.8), (40.6, -2.6, 10.0, 7.2), (43.2, .8, 8.4, 4.6), (44.6, 3.0, 6.6, 2.2)]
SK = [(y, b - 1.0, fr + .1, w + .7) for y, b, fr, w in SK]
nose = [tube([at(10.6, 26.2, 0), at(13.4, 30.2, 0), at(14.7, 33.2, 0)], np.array([1.4, 1.8, 2.3]) * S, n=16, m=12)] + [ball(at(12.8, 33.8, 2.1 * k), V(1.7, 1.4, 1.5) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.1)] + [ball(at(-1.0, 29.4, 13.0 * k), V(1.7, 4.4, 3.0) * S, rot((0, 1, 0), 26 * k), n=20) for k in (1, -1)] + [ball(at(7.6, 32.6, 7.2 * k), V(1.9, 2.4, 3.6) * S, n=18) for k in (1, -1)] + nose, voxel=.0064, soft=3), face, SKIN, "head", rough=.46, share=1.8)
def on_face(y, z, off=0.0): w, fr, b = (np.interp(y, [r[0] for r in SK], [r[i] for r in SK]) for i in (3, 2, 1)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.1) ** (1 / 2.1) + off, y, z)
for k in (1, -1):
    n = V(1, -.10, .10 * k); n /= np.linalg.norm(n); e = at(8.0, 28.4, 6.0 * k); f.eye(e, 3.5 * S, n, (.15, .09, .055), wide=.95)
    for lo, hi, ang, slant, tone in ((6, 71, 7, -6, SKIN_ * 1.12), (6, 48, 190, 0, SKIN_)):          # he looks at it from above, whatever it is
        ln = rot((1, 0, 0), slant * k) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); M3 = np.stack([u, ln, np.cross(u, ln)], 1); f.add(turned(e, [(np.cos(q) * 3.9 * S, np.sin(q) * 3.9 * S) for q in a] + [(np.cos(a[-1]) * 3.4 * S, 3.55 * S * np.sin(a[-1]))], M3, 30), tone, SKIN, "head", rough=.45, share=.6)
        if ang < 90: f.add(tube([e + (ln * np.cos(a[-1]) * 3.95 + M3 @ V(np.cos(w), 0, np.sin(w)) * 4.02 * np.sin(a[-1])) * S for w in np.linspace(-1.45, 1.45, 13)], np.interp(np.linspace(-1, 1, 13), [-1, 0, 1], [.18, .34, .18]) * S, n=8, m=26), INK, HAIR, "head", rough=.7, share=.25)
    g = at(13.3, 28.6, 6.2 * k); gz = rot((0, 1, 0), -13 * k); f.add(tube([g + gz @ (V(0, 4.9 * np.cos(t), 5.3 * np.sin(t)) * S) for t in np.arange(24) * 2 * np.pi / 24], [.66 * S] * 24, n=10, m=52, closed=True), VIO * 1.25, LEATHER, "head", rough=.12, share=.5)          # round, violet, and with nothing in them
    f.add(tube([g + gz @ (V(-.1, .8, 5.3 * k) * S), at(7.6, 27.8, 13.3 * k), at(-.4, 27.4, 14.0 * k)], np.array([.55, .5, .45]) * S, n=8, m=16), VIO * 1.25, LEATHER, "head", rough=.12, share=.25)
    up = 1.9 if k < 0 else 0; f.add(clay([tube([on_face(22.4 - up * .5, 2.6 * k, .7), on_face(20.6 - up, 6.6 * k, .9), on_face(21.8 - up, 10.8 * k, .8)], np.array([.75, .95, .4]) * S, n=12, m=18)], voxel=.0046, soft=1), HAIR_, HAIR, "head", rough=.8, share=.35)
    f.add(tube([on_face(36.4, .5 * k, .55), on_face(36.7, 2.8 * k, .55), on_face(37.8, 5.7 * k, .35)], np.array([.42, .60, .16]) * S, n=8, m=16), HAIR_, HAIR, "head", rough=.8, share=.3)          # a moustache drawn with a ruler
f.add(tube([at(14.5, 27.6, 1.2), at(14.9, 27.0, 0), at(14.5, 27.6, -1.2)], [.55 * S] * 3, n=8, m=10), VIO * 1.25, LEATHER, "head", rough=.12, share=.2)
zs = np.linspace(-1, 1, 21); mouth = lambda t: 39.6 + .9 * (1 - t * t) - .7 * max(0, -t)
f.add(tube([on_face(mouth(t), t * 4.6, .12) for t in zs], np.interp(np.abs(zs), [0, .8, 1], [.36, .32, .16]) * S, n=8, m=32), V(.10, .02, .02), SKIN, "head", rough=.6, share=.3); f.add(tube([on_face(mouth(t) + .85, t * 3.7, .1) for t in zs], np.interp(np.abs(zs), [0, .7, 1], [.66, .50, .1]) * S, n=12, m=40), LIP, SKIN, "head", rough=.5, share=.7); f.add(tube([on_face(mouth(t) - .62, t * 3.9, .05) for t in zs], np.interp(np.abs(zs), [0, .25, .7, 1], [.34, .42, .32, .1]) * S, n=12, m=40), LIP * .85, SKIN, "head", rough=.5, share=.7)

# ---- the hat: a little to one side, and it took an hour to look as if it had not
M = rot((1, 0, 0), 7) @ rot((0, 0, 1), 3); c0 = at(-.4, 18.6, 0)
f.add(turned(c0, [(h * S, r * S) for h, r in ((-.6, 12.4), (0, 13.4), (4, 13.9), (8.4, 13.7), (12.0, 11.8), (15.0, 8.2), (16.6, 4.2), (17.0, .3))], M, 64, squash=(1.0, 1.0)), cloth_of(VIO), CLOTH, "head", rough=.5, share=1.1)
f.add(turned(c0, [(.2 * S, 13.4 * S), (.4 * S, 14.4 * S), (3.2 * S, 14.75 * S), (6.0 * S, 14.6 * S), (6.3 * S, 13.6 * S)], M, 64), cloth_of(MUST * 1.05), CLOTH, "head", rough=.5, share=.6)
f.add(clay([box(c0 + M @ (V(1, 3.2, -14.8) * S), V(2.6, 2.3, .7) * S, M, bevel=.5)], voxel=.005, soft=1), cloth_of(MUST * V(1.10, 1.14, 1.3)), CLOTH, "head", rough=.5, share=.2)          # the bow of the band
T = np.arange(64) * 2 * np.pi / 64; lift = lambda r, a: (r - 13) * .02 + 3.4 * (max(0, r - 13.5) / 8) ** 1.7 * abs(np.sin(a)) ** 1.5 - 1.0 * (max(0, r - 13.5) / 8) * abs(np.cos(a)) ** 2
f.add(grid([[c0 + M @ (V(r * np.cos(a) * .97, lift(r, a) + h, r * np.sin(a)) * S) for a in T] for r, h in ((12.6, .5), (15.6, .5), (18.6, .55), (20.8, .9), (22.6, .2), (22.6, -1.0), (20.8, -1.9), (18.6, -1.8), (15.6, -1.9), (12.6, -2.0))]), cloth_of(VIO * 1.08), CLOTH, "head", rough=.5, share=1.0)

# ---- sleeves, cuffs, and hands that do not touch just anything
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 4.0 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .17); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .006, -.05 * z), a_, (a_ + e) / 2, e, (e + w) / 2, w - d * 2.2 * S], R_([4.8, 6.1, 5.7, 5.3, 5.0, 4.9]), n=26, m=44)], voxel=.0066, soft=2, shape=lambda P, N, e=e: P + N * (.0040 * np.sin((P - e) @ V(.2, 1, .3 * z) * 130) * np.exp(-(np.linalg.norm(P - e, axis=1) / .070) ** 2))[:, None]), cloth_of(MUST), CLOTH, arm, rough=.62, share=1.1, shade=.6, moves=True)
    fr_ = np.stack([u, d, np.cross(u, d)], 1); white = q == "l" and not BARE
    f.add(turned(w, [(x * S, r * S) for x, r in ((-3.4, 4.2), (-3.0, 5.3), (.6, 5.2), (1.0, 4.7), (.6, 3.6))], fr_, 32), WHITE, CLOTH, "fore_" + q, rough=.6, share=.4, moves=True); f.add(ball(w - d * 1.2 * S - c_ * 5.2 * S, V(1, 1, 1) * .9 * S, n=12), VIO * 1.2, LEATHER, "fore_" + q, rough=.12, share=.12, moves=True)
    tone = (lambda P, N: WHITE * V(1.05, 1.05, 1.08) * (1 + .03 * noise(P, 22, 1)[:, None])) if white else (lambda P, N: SKIN_ * 1.06 * (1 + .06 * noise(P, 22, 1)[:, None])); g_ = 1.10 if white else 1.0
    fist = [tube([w - d * 1.4 * S, w + d * 1.6 * S], R_([3.0, 3.4]) * g_, n=18, m=8), ball(h, R_((4.1, 4.2, 2.9)) * g_, np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .86), (-.5, 1.0), (.5, 1.0), (1.5, .88)):          # long fingers; round the cane on the right, easy on the left
        P_ = [h + (d * 1.0 + u * 2.15 * o_) * S, h + (d * 5.4 * l_ + u * 2.2 * o_ - c_ * .2) * S] + ([h + (d * 7.2 * l_ + u * 2.1 * o_ + c_ * 2.4) * S, h + (d * 5.0 * l_ + u * 2.05 * o_ + c_ * 4.3) * S] if q == "r" else [h + (d * 8.4 * l_ + u * 2.35 * o_ + c_ * .9) * S, h + (d * 10.6 * l_ + u * 2.45 * o_ + c_ * 2.6) * S]); fist.append(tube(P_, R_([1.32, 1.45, 1.30, 1.05]) * g_, n=12, m=20))
    fist.append(tube([h + (u * 2.8 - d * 1.8 + c_ * 1.0) * S, h + (u * 4.8 + d * 1.6 + c_ * 2.8) * S, h + (u * (2.6 if q == "r" else 5.0) + d * 4.4 + c_ * 4.6) * S], R_([1.65, 1.55, 1.2]) * g_, n=12, m=16)); f.add(clay(fist, voxel=.0050, soft=2), tone, CLOTH if white else SKIN, "hand_" + q, rough=.5, share=1.0, shade=.6, moves=True)
    if white: f.add(turned(w + d * .9 * S, [(-1.0 * S, 4.0 * S), (-.7 * S, 5.0 * S), (1.0 * S, 4.4 * S), (1.3 * S, 3.4 * S)], fr_, 28), VIO * 1.1, CLOTH, "hand_" + q, rough=.5, share=.2, moves=True)

# ---- trousers with a crease, violet socks, white shoes. Nobody has ever stepped on them
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 7 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(87.5), Y(95), P[:, 1]), "shin_" + q: smooth(Y(87.5), Y(95), P[:, 1])}
    f.add(clay([tube([X(0, 74, -.8), X(.3, 82), X(.6, 91), X(-.6, 97), X(-1.0, 101.6)], np.array([7.0, 7.0, 6.1, 5.9, 6.4]) * S, n=26, m=34)], voxel=.0066, soft=2, shape=lambda P, N, z=z: P + V(1, 0, 0) * (.010 * np.exp(-((P[:, 2] - 7 * z * S) / .010) ** 2) * (N[:, 0] > .3))[:, None]), cloth_of(MUST), CLOTH, leg, rough=.62, share=.9, shade=.7)
    f.add(tube([X(-.8, 99), X(-1.0, 108.6)], np.array([4.6, 4.7]) * S, n=22, m=8), cloth_of(VIO), CLOTH, "shin_" + q, rough=.7, share=.3, shade=.7)
    flat = lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .012), P[:, 2]], 1)
    f.add(clay([tube([X(-1.4, 107.2), X(-1.2, 109.6)], np.array([5.3, 6.2]) * S, n=20, m=8), ball(X(-1.6, 111.8), V(7.4, 5.4, 6.5) * S, n=24), ball(X(6, 112), V(9.2, 4.9, 6.4) * S, n=26)], voxel=.0060, soft=3, shape=flat), WHITE * V(1.02, 1.02, 1.05), LEATHER, "foot_" + q, rough=.18, share=.9, shade=.7)
    f.add(clay([ball(X(10.6, 112.8), V(5.4, 4.3, 6.4) * S, n=22), ball(X(15, 113.8), V(4.8, 2.9, 4.2) * S, n=20)], voxel=.0056, soft=3, shape=flat), VIO * 1.15, LEATHER, "foot_" + q, rough=.12, share=.6, shade=.7)
    ring = [(-8.8, 0), (-7, 4.7), (-1, 6.5), (6, 6.8), (12, 6.2), (17, 3.7), (19.6, 0), (17, -3.7), (12, -6.2), (6, -6.8), (-1, -6.5), (-7, -4.7)]; f.add(clay([grid([[X(x * k, y, dz * k) for x, dz in ring] for y, k in ((114.8, .97), (115.0, 1.0), (116.4, 1.0), (116.55, .97))])], voxel=.0056, soft=1), MUST * .9, LEATHER, "foot_" + q, rough=.3, share=.3, shade=.7)
    for i, y in enumerate((107.6, 109.0)): f.add(tube([X(4.2 + i * 2.6, y - .4, -2.4), X(5.2 + i * 2.6, y - .9, 0), X(4.2 + i * 2.6, y - .4, 2.4)], [.42 * S] * 3, n=8, m=10), VIO, CLOTH, "foot_" + q, rough=.6, share=.1, shade=.7)

if not BARE:                                         # the cane: it is not for walking
    p = J["prop"]; f.add(tube([p + V(0, .11, 0), p + V(0, -.26, 0), p + V(0, -.635, 0)], [.018, .0165, .014], n=14, m=20), VIO * 1.15, LEATHER, "prop", rough=.12, share=.6, moves=True)
    f.add(ball(p + V(0, .165, 0), V(1, 1, 1) * .047, n=24), WHITE, STONE, "prop", rough=.08, share=.5, moves=True)
    for y, r, h_ in ((.112, .026, .020), (-.635, .021, .024)): f.add(turned(p + V(0, y, 0), [(-h_, r * .7), (-h_ * .8, r), (h_ * .8, r), (h_, r * .7)], None, 24), V(.86, .56, .08), METAL, "prop", rough=.2, metal=.4, share=.15, moves=True)
print("built dieudonne", f.build(os.path.join(ARGS[0], "dieudonne.bin")), flush=True)

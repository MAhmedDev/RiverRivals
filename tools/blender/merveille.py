"""Merveille, ten thousand bottle caps (Kinshasa). Measured off review/reference/merveille.   tools/build_models.sh sculpted merveille
blender -b --factory-startup --python-exit-code 1 --python tools/blender/merveille.py -- <folder> [bare]      bare: without slingshot and ammunition, for measuring"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.76 / 122.7
at = lambda x, y, z: V(x * S, (116.6 - y) * S, z * S)  # forward from her middle, height in the drawing, to her right
Y = lambda y: (116.6 - y) * S
SKIN_, LIP, UNDER, BOOT, INK, HAIR_, STEEL_ = V(.375, .212, .135), V(.40, .165, .118), V(.200, .075, .330), V(.80, .78, .84), V(.03, .015, .03), V(.03, .02, .024), V(.62, .66, .74)
CAPS = [V(.80, .055, .045), V(.050, .190, .74), V(.96, .76, .060), V(.040, .42, .165), V(.86, .85, .88), V(.96, .43, .030)]

J = dict(root=V(0, 0, 0), hips=at(0, 88, 0), spine=at(0, 76, 0), chest=at(0, 60, 0), neck=at(0, 48.6, 0), head=at(.6, 44.4, 0), skirt_f=at(8, 90, 0), skirt_b=at(-8, 90, 0), cape1=at(-14, 54, 0), cape2=at(-18, 66, 0), cape3=at(-20, 78, 0), hair=at(-1, 13, 0), float=V(0, 1.0, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 53.6, 14 * z), "fore_" + q: at(-1.4, 62.6, 26 * z), "hand_" + q: at(.4, 73.6, 35.2 * z), "leg_" + q: at(0, 92, 11 * z), "shin_" + q: at(.4, 101, 11 * z), "foot_" + q: at(-.6, 109, 11 * z)})
J["prop"] = at(2.0, 78.6, 37.4); J["prop_l"] = at(2.0, 78.6, -37.4)
f = Figure(J, extra=dict(prop_l="hand_l"))
def cloth_of(c, k=.06, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])
def trunk(P): a = smooth(Y(72), Y(58), P[:, 1]); b = smooth(Y(74), Y(88), P[:, 1]); return {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)}
frame = lambda n: (lambda n, u: np.stack([u / np.linalg.norm(u), n, np.cross(u / np.linalg.norm(u), n)], 1))(n / np.linalg.norm(n), np.cross(V(0, 1, .02), n / np.linalg.norm(n)))

# ---- caps, one die for all of them: ten teeth, a rim, a flat top
TEETH = 10; A = np.arange(2 * TEETH) * np.pi / TEETH; ODD = np.arange(2 * TEETH) % 2
def cap(p, n, r, turn=0.0):
    M = frame(n); a = A + turn; n_ = len(A); up = np.where(ODD, .84, 1.0) * r, np.where(ODD, .80, .93) * r, np.full(n_, .74) * r
    rows = [(up[0], -.10 * r), (up[1], .20 * r), (up[1], .20 * r), (up[2], .36 * r), (up[2], .36 * r)]          # rows twice where an edge has to stay sharp
    P = np.concatenate([p + (np.stack([k * np.cos(a), np.full(n_, h), k * np.sin(a)], 1) * S) @ M.T for k, h in rows]); T = [t for q in (0, 2) for i in range(n_) for t in ((q * n_ + i, q * n_ + (i + 1) % n_, (q + 1) * n_ + i), (q * n_ + (i + 1) % n_, (q + 1) * n_ + (i + 1) % n_, (q + 1) * n_ + i))] + [(4 * n_, 4 * n_ + i, 4 * n_ + i + 1) for i in range(1, n_ - 1)]
    T = np.array(T); g = np.cross(P[T[0, 1]] - P[T[0, 0]], P[T[0, 2]] - P[T[0, 0]]); return P, (T if g @ (P[T[0]].mean(0) - p) > 0 else T[:, ::-1])
BAG = {}
def put(p, n, r, colour, bone, moves=False): BAG.setdefault((colour % 6, bone if isinstance(bone, str) else "trunk", moves), []).append(cap(p, n, r, .37 * len(BAG) + p[1] * 40))

# ---- the costume: a barrel of caps on a dark shirt. You hear it three streets away
BODY = [(46.6, 8.6), (49.6, 14), (53, 18.4), (58, 22.6), (63, 25.4), (69, 26.8), (77, 27.2), (84, 26.0), (91, 23.4), (97, 20.0), (101.4, 16.4), (102.6, 12)]
B = spline([(Y(y), w, 0) for y, w in BODY], 200); wide = lambda y: np.interp(Y(y), B[::-1, 0], B[::-1, 1])
def skin(t, y, off=0.0):
    w = wide(y); d = (wide(y + .6) - wide(y - .6)) / 1.2; c, s = np.cos(t), np.sin(t); n = V(c / .85, d * -1.0 * -1, s); n = V(c / .85, d, s); n /= np.linalg.norm(n); return V((w * (.86 if c > 0 else .82) * c) * S, Y(y), w * s * S) + n * off * S, n
f.add(clay([tower([(Y(y), -.80 * w * S, .84 * w * S, .98 * w * S) for y, w in BODY], 2.0)], voxel=.011, soft=3), cloth_of(UNDER), CLOTH, trunk, rough=.9, share=.55)
k = 0
for i, (y, r) in enumerate(((50.6, 4.7), (57.6, 5.2), (65.6, 5.3), (73.8, 5.3), (82.0, 5.3), (90.0, 5.1), (97.4, 4.7))):
    n_ = int(round(2 * np.pi * wide(y) * .93 / (r * 1.86)))
    for j in range(n_): t = (j + .5 * (i % 2)) * 2 * np.pi / n_; p, n = skin(t, y, .5); put(p, n + V(0, .10, 0), r, [0, 4, 2, 1, 5, 3, 4, 0, 1, 2, 3, 5, 1, 4, 5, 0, 2, 3, 1][(j + i * 7) % 19], "trunk"); k += 1
f.add(tube([at(16.2 * .85 * np.cos(t), 101.6, 16.2 * np.sin(t)) for t in np.arange(28) * 2 * np.pi / 28], [1.5 * S] * 28, n=8, m=56, closed=True), UNDER * 1.4, CLOTH, "hips", rough=.9, share=.4)

# ---- hood and face
HD = [(10.2, -5, 3.4, 5), (12, -8.6, 6.8, 9.2), (16, -11.8, 9.4, 12.8), (21, -13.6, 10.4, 14.8), (28, -14.4, 9.6, 15.3), (34, -13.2, 8.4, 14.0), (39, -10.8, 7.6, 11.8), (43, -7.0, 7.8, 9.0), (47.4, -6.4, 6.8, 8.2), (50, -6, 6, 8)]
HB = spline([(Y(y), b, fr, w) for y, b, fr, w in HD], 160)
def hood(t, y, off=0.0):
    b, fr, w = (np.interp(Y(y), HB[::-1, 0], HB[::-1, i]) for i in (1, 2, 3)); c, s = np.cos(t), np.sin(t); g = lambda yy: np.interp(Y(yy), HB[::-1, 0], HB[::-1, 3]); d = (g(y + .6) - g(y - .6)) / 1.2; n = V(c, d, s); n /= np.linalg.norm(n)
    return at((b + fr) / 2 + (fr - b) / 2 * c, y, w * s) + n * off * S, n
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in HD], 2.0)], voxel=.0078, soft=3), cloth_of(UNDER * 1.15), CLOTH, "head", rough=.85, share=.8)
SK = [(17, -5, 7.4, 8), (20.4, -8, 10.8, 11), (25, -9, 12.4, 12.3), (30, -9, 13.0, 12.5), (35, -8, 12.8, 11.4), (39, -5, 11.8, 9.0), (42.8, -1, 9.8, 5.4), (44.8, 2, 7.4, 2.6)]
def on_face(y, z, off=0.0): w, fr, b = (np.interp(y, [r[0] for r in SK], [r[i] for r in SK]) for i in (3, 2, 1)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.1) ** (1 / 2.1) + off, y, z)
def face(P, N): r = np.exp(-((P[:, 1] - Y(34.4)) / .022) ** 2) * np.exp(-((np.abs(P[:, 2]) - 7.6 * S) / .036) ** 2) * smooth(.05, .13, P[:, 0]) * .45; return SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.75, .06, .05))
nose = [tube([at(11.8, 27.6, 0), at(13.8, 30.6, 0), at(14.8, 32.4, 0)], np.array([1.3, 1.7, 2.3]) * S, n=16, m=12)] + [ball(at(13.4, 33.0, 2.0 * k), V(1.5, 1.3, 1.5) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.1)] + [ball(at(8.4, 34.2, 7.4 * k), V(3.0, 3.0, 3.6) * S, n=20) for k in (1, -1)] + nose, voxel=.0060, soft=3), face, SKIN, "head", rough=.46, share=1.5)
for k in (1, -1):
    n = V(1, .02, .12 * k); n /= np.linalg.norm(n); e = at(9.2, 28.0, 5.5 * k); f.eye(e, 3.75 * S, n, (.17, .10, .055), wide=1.0)
    for lo, hi, ang, tone in ((6, 52, 6, SKIN_ * 1.05), (6, 46, 190, SKIN_)):          # wide awake: carnival is tomorrow
        ln = rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); M3 = np.stack([u, ln, np.cross(u, ln)], 1); f.add(turned(e, [(np.cos(q) * 4.15 * S, np.sin(q) * 4.15 * S) for q in a] + [(np.cos(a[-1]) * 3.65 * S, 3.8 * S * np.sin(a[-1]))], M3, 30), tone, SKIN, "head", rough=.45, share=.6)
        if ang < 90: f.add(tube([e + (ln * np.cos(a[-1]) * 4.2 + M3 @ V(np.cos(w), 0, np.sin(w)) * 4.3 * np.sin(a[-1])) * S for w in np.linspace(-1.5, 1.5, 13)], np.interp(np.linspace(-1, 1, 13), [-1, 0, 1], [.24, .46, .24]) * S, n=8, m=26), INK, HAIR, "head", rough=.7, share=.3)
    f.add(clay([tube([on_face(23.0, 2.6 * k, .7), on_face(21.2, 6.0 * k, .8), on_face(22.4, 9.8 * k, .6)], np.array([.7, .95, .4]) * S, n=12, m=18)], voxel=.0046, soft=1), HAIR_, HAIR, "head", rough=.8, share=.35)
    for y, z in ((32.6, 9.6), (35.0, 8.6)): f.add(ball(on_face(y, z * k, .9 + (y > 34) * .9), V(.7, 1, 1) * 1.05 * S, n=12), CAPS[2], CLOTH, "head", rough=.5, fixed=True)          # two yellow dots a side: for carnival, and for luck
zs = np.linspace(-1, 1, 25); top = lambda t: 36.6 - 1.0 * t * t; bot = lambda t: 41.6 - 6.0 * t * t if abs(t) < 1 else top(t); W_ = 6.3
def patch(lo, hi, off, thick=.8, zz=zs * .985): return grid([[on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off) for k in np.linspace(0, 1, 7)] + [on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off - thick) for k in np.linspace(1, 0, 7)] for t in zz])
teeth = lambda t: top(t) + (bot(t) - top(t)) * .55
f.add(patch(top, bot, .35), V(.14, .015, .03), SKIN, "head", rough=.5, share=.4, fixed=True)
for lo, hi in ((-.93, -.40), (-.02, .93)): f.add(patch(lambda t: top(t) + .1, teeth, .75, zz=np.linspace(lo, hi, 11)), V(.93, .90, .84), STONE, "head", rough=.15, share=.2, fixed=True)          # one is missing, and not missed
for lip, o, w_ in ((top, -.2, [.52, .45, .25]), (bot, .2, [.68, .52, .25])): f.add(tube([on_face(lip(t) + o, t * W_, .42) for t in zs], np.interp(np.abs(zs), [0, .75, 1], w_) * S, n=10, m=36), LIP, SKIN, "head", rough=.45, share=.35)
for t, y, c, r in ((1.22, 27.6, 0, 4.4), (.84, 19.8, 4, 4.4), (.31, 15.4, 1, 4.4), (-.31, 15.4, 5, 4.4), (-.84, 19.8, 2, 4.4), (-1.22, 27.6, 3, 4.4), (2.52, 24, 0, 4.4), (2.62, 15.8, 4, 4.4), (-2.62, 15.8, 1, 4.4), (-2.52, 24, 2, 4.4), (3.14, 26.4, 5, 4.4), (2.7, 33.6, 3, 4.4), (-2.7, 33.6, 0, 4.4), (1.05, 12.2, 2, 4.2), (-1.05, 12.2, 3, 4.2), (2.15, 11.8, 0, 4.2), (-2.15, 11.8, 5, 4.2), (0, 11.4, 0, 3.8), (3.14, 11.6, 1, 4.2), (1.76, 21.4, 5, 4.2), (-1.76, 21.4, 0, 4.2), (1.80, 31, 2, 4.2), (-1.80, 31, 4, 4.2)): p, n = hood(t, y, .4); put(p, n, r, c, "head")
for (y0, z0), (y1, z1), c in (((17, 12), (11, 23), 3), ((13, 7), (2.4, 12.4), 2), ((11, 0), (-1.4, 0), 5), ((13, -7), (2.4, -12.4), 0), ((17, -12), (11, -23), 1)):          # five wires that nod when she does
    a, b = at(-1, y0, z0), at(-1.6, y1, z1); f.add(tube([a, (a + b) / 2, b], [.95 * S, .85 * S, .8 * S], n=8, m=8), STEEL_, METAL, "hair", rough=.25, metal=.6, share=.2)
    n = V(.80, .60, 0); f.add(turned(b, [(-.7 * S, 1.0 * S), (-.6 * S, 4.3 * S), (.6 * S, 4.3 * S), (.7 * S, 1.0 * S)], frame(n), 10), STEEL_, METAL, "hair", rough=.25, metal=.6, share=.12, fixed=True); put(b + n * .5 * S, n, 4.8, c, "hair"); put(b - n * .5 * S, -n, 4.8, c + 1, "hair")

# ---- arms, just as heavy
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 4.0 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .17); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .004, -.05 * z), a_, (a_ + e) / 2, e, (e + w) / 2, w], R_([5.4, 6.4, 5.8, 5.5, 5.0, 4.6]), n=26, m=40)], voxel=.0080, soft=2), cloth_of(UNDER), CLOTH, arm, rough=.9, share=.55, shade=.6, moves=True)
    f.add(tube([w - d * .2 * S + (np.cos(t) * u + np.sin(t) * c_) * 4.3 * S for t in np.arange(16) * 2 * np.pi / 16], [1.2 * S] * 16, n=8, m=32, closed=True), UNDER * 1.5, CLOTH, "fore_" + q, rough=.9, share=.2, moves=True)
    i = 0
    for A_, B_, bone, L in ((a_, e, "arm_" + q, ((.20, 5.9), (.72, 5.7))), (e, w, "fore_" + q, ((.24, 5.4), (.78, 5.0)))):
        dd = (B_ - A_) / np.linalg.norm(B_ - A_); u1 = V(1, 0, 0) - dd * dd[0]; u1 /= np.linalg.norm(u1); u2 = np.cross(dd, u1); u2 = u2 if u2[1] > 0 else -u2          # u2: outwards and up
        for s_, r_ in L:
            for g in (-68, 0, 68): g_ = np.radians(g + (34 if i // 3 % 2 else 0) * 0); n = u2 * np.cos(g_) + u1 * np.sin(g_); put(A_ + (B_ - A_) * s_ + n * r_ * S, n, 4.3, i * 5 + (2 if q == "l" else 0) + i // 3, bone, True); i += 1
    fist = [tube([w - d * 1.4 * S, w + d * 1.6 * S], R_([3.3, 3.7]), n=18, m=8), ball(h, R_((4.4, 4.4, 3.2)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * 1.0 + u * 2.3 * o_) * S, h + (d * 5.0 * l_ + u * 2.35 * o_ - c_ * .2) * S, h + (d * 6.6 * l_ + u * 2.25 * o_ + c_ * 2.5) * S, h + (d * 4.4 * l_ + u * 2.15 * o_ + c_ * 4.5) * S], R_([1.42, 1.58, 1.42, 1.15]), n=12, m=20))
    fist.append(tube([h + (u * 3.0 - d * 1.8 + c_ * 1.2) * S, h + (u * 4.9 + d * 1.4 + c_ * 3.3) * S, h + (u * 2.6 + d * 3.8 + c_ * 5.0) * S], R_([1.75, 1.65, 1.3]), n=12, m=16)); f.add(clay(fist, voxel=.0052, soft=2), lambda P, N: SKIN_ * 1.05 * (1 + .06 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.48, share=.9, shade=.6, moves=True)
for (c, bone, mv), L in BAG.items(): f.add(join(L), CAPS[c], LEATHER, trunk if bone == "trunk" else bone, rough=.16, fixed=True, moves=mv, share=.1)

# ---- white boots with a red line, made for standing on one spot and shaking
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 11 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(98), Y(103), P[:, 1]), "shin_" + q: smooth(Y(98), Y(103), P[:, 1])}
    f.add(tube([X(0, 90), X(0, 104)], np.array([6.4, 5.8]) * S, n=16, m=8), UNDER, CLOTH, leg, rough=.9, share=.2, shade=.7)
    def boot(P, q=q): t = smooth(Y(105), Y(110), P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    f.add(clay([tube([X(-1, 100.4), X(-.8, 105), X(-.4, 110)], np.array([8.6, 8.6, 8.8]) * S, n=26, m=16), ball(X(5.0, 111.6), V(10.4, 5.6, 9.2) * S, n=30), ball(X(-2.2, 111.8), V(8.4, 5.0, 8.6) * S, n=20)], voxel=.0076, soft=3, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .004), P[:, 2]], 1)), lambda P, N: BOOT * (1 + .05 * noise(P, 9, 1)[:, None]), LEATHER, boot, rough=.24, share=.7, shade=.7)
    f.add(tube([X(-1 + 8.5 * np.cos(t), 100.4, 8.5 * np.sin(t)) for t in np.arange(18) * 2 * np.pi / 18], [1.2 * S] * 18, n=8, m=32, closed=True), BOOT * .9, LEATHER, "shin_" + q, rough=.3, share=.2, shade=.7)
    ring = [(-10.4, 0), (-8.4, 6.2), (-2, 8.7), (5, 9.2), (12, 6.8), (15.6, 0), (12, -6.8), (5, -9.2), (-2, -8.7), (-8.4, -6.2)]; f.add(tube([X(x, 112.9, dz) for x, dz in ring], [.85 * S] * 10, n=8, m=44, closed=True), CAPS[0], LEATHER, "foot_" + q, rough=.3, share=.3, shade=.7)

if not BARE:                                         # the slingshot, from the mango tree behind the house; one round in the other hand
    p = J["prop"]; wood = lambda P, N: V(.46, .245, .115) * (1 + .20 * np.sin(P[:, 1] * 160 + 6 * noise(P, 9, 3)) * .5)[:, None]; k = .0145
    f.add(clay([tube([p + V(0, -.13, 0), p, p + V(0, .15, 0)], [.030, .028, .030], n=16, m=14)] + [tube([p + V(0, .13, 0), p + V(0, .24, .095 * s_), p + V(0, .42, .135 * s_)], [.030, .027, .025], n=16, m=18) for s_ in (1, -1)], voxel=.0066, soft=3), wood, WOOD, "prop", rough=.45, share=.6, moves=True)
    for s_ in (1, -1): f.add(turned(p + V(0, .375, .128 * s_), [(-.030, .024), (-.026, .034), (.026, .034), (.030, .024)], None, 20), UNDER * 1.3, CLOTH, "prop", rough=.8, share=.15, moves=True); f.add(tube([p + V(0, .375, .128 * s_), p + V(-.07, .29, .08 * s_), p + V(-.115, .255, .026 * s_)], [.011, .009, .010], n=8, m=14), V(.05, .03, .045), LEATHER, "prop", rough=.5, share=.12, moves=True)
    f.add(clay([box(p + V(-.118, .255, 0), V(.012, .032, .042), bevel=.4)], voxel=.005, soft=1), V(.36, .13, .07), LEATHER, "prop", rough=.6, share=.12, moves=True); f.add(cap(p + V(.030, .165, 0), V(1, 0, 0), 3.4), CAPS[0], LEATHER, "prop", rough=.16, fixed=True, moves=True)
    dl = J["hand_l"] - J["fore_l"]; dl /= np.linalg.norm(dl); m = J["hand_l"] + dl * 11.5 * S + V(.040, 0, 0); [f.add(cap(m + V(.004 * s_, 0, 0), V(s_, .15, 0), 4.6), CAPS[2 if s_ > 0 else 5], LEATHER, "prop_l", rough=.16, fixed=True, moves=True) for s_ in (1, -1)]
print("built merveille", f.build(os.path.join(ARGS[0], "merveille.bin")), flush=True)

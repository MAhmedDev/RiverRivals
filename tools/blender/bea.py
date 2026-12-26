"""Mama Béa, undefeated since Sunday (Kinshasa). Measured off review/reference/bea.   tools/build_models.sh sculpted bea
blender -b --factory-startup --python-exit-code 1 --python tools/blender/bea.py -- <folder> [bare]      her hands are all she needs: bare makes no difference"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]
S = 1.74 / 117.0
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from her middle, height in the drawing, to her right
Y = lambda y: (116 - y) * S
SKIN_, LIP, SUIT, CLOTH_, LINING, YEL, BLUE, WHITE, BELT, ENAMEL, BOOT, LACE, LID = V(.42, .235, .145), V(.40, .150, .110), V(.030, .36, .32), V(.74, .125, .035), V(.42, .050, .060), V(.92, .62, .10), V(.055, .085, .40), V(.90, .86, .78), V(.16, .070, .035), V(.70, .075, .110), V(.78, .75, .82), V(.76, .06, .035), V(.42, .070, .150)

J = dict(root=V(0, 0, 0), hips=at(0, 79, 0), spine=at(0, 69, 0), chest=at(0, 57, 0), neck=at(0, 45, 0), head=at(1, 41, 0), cape1=at(-20.0, 47, 0), cape2=at(-21.6, 62, 0), cape3=at(-23.4, 78, 0), skirt_f=at(10, 79, 0), skirt_b=at(-10, 79, 0), hair=at(-2, 12, -9), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 50, 17.6 * z), "fore_" + q: at(-1.5, 62, 27 * z), "hand_" + q: at(1, 75.4, 35 * z), "leg_" + q: at(0, 81, 11 * z), "shin_" + q: at(.8, 92, 11 * z), "foot_" + q: at(0, 108, 11 * z)})
J["prop"] = at(2.4, 80, 36.6)
f = Figure(J)
def cloth_of(c, k=.06, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])
def trunk(P): a = smooth(Y(67), Y(58), P[:, 1]); b = smooth(Y(69), Y(78), P[:, 1]); return {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)}

# ---- the ring suit: sequins, a neckline with a gold edge
BODY = [(42.4, -6, 5, 8), (45.6, -10, 9, 15.4), (51, -12.4, 12.4, 18.8), (59, -13.6, 15.6, 20.6), (67, -14.6, 17.8, 21.8), (75, -15.6, 18.8, 22.8), (82, -14.6, 17.0, 21.8), (87.6, -11, 12.4, 16.4), (91, -6, 7, 9.4)]
B = spline([(Y(y), b, fr, w) for y, b, fr, w in BODY], 200)
def skin(t, y, off=0.0):
    """A point on the body: t round it from the front (towards her right), and which way is out there."""
    k = np.array([np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)]); c, s = np.cos(t), np.sin(t); q = 2 / 2.2; p = V(((k[0] + k[1]) / 2 + (k[1] - k[0]) / 2 * np.sign(c) * abs(c) ** q) * S, Y(y), k[2] * np.sign(s) * abs(s) ** q * S)
    n = V(c, np.interp(y, [43, 50, 60, 76, 88], [.9, .4, .12, 0, -.6]), s); n /= np.linalg.norm(n); return p + n * off * S, n
def suit(P, N):
    y = 116 - P[:, 1] / S; z = P[:, 2] / S; line = np.where(P[:, 0] > 0, 57.5 - 13.5 * (z / 10.4) ** 2, 47 - 3 * (z / 10.4) ** 2); spark = noise(P, 60, 6) > .78
    c = SUIT * (1 + .06 * noise(P, 8, 3)[:, None]) * (1 + .55 * spark[:, None]); skin_ = y < line; return np.where(skin_[:, None], SKIN_, c)
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BODY], 2.2)] + [ball(at(8.6, 60.5, 0), V(8.6, 8.4, 17.0) * S, n=30)], voxel=.0076, soft=4), suit, LEATHER, trunk, rough=.34, share=2.0)
def on_suit(y, z, off): fr, b, w = (np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (2, 1, 3)); m = (fr + b) / 2; x = m + (fr - m) * max(0, 1 - abs(z / w) ** 2.2) ** (1 / 2.2); ball_ = 1 - ((y - 60.5) / 8.4) ** 2 - (z / 17.0) ** 2; return at(max(x, 8.6 + 8.6 * np.sqrt(max(0, ball_))) + off, y, z)
f.add(tube([on_suit(57.5 - 13.5 * (z / 10.4) ** 2, z, .2) for z in np.linspace(-10.6, 10.6, 25)], [.85 * S] * 25, n=8, m=60), YEL, CLOTH, "chest", rough=.4, share=.4)
# ---- the belt, undefeated since Sunday
T = np.arange(56) * 2 * np.pi / 56
f.add(grid([[skin(t, y + .8 * np.cos(t), o)[0] for t in T] for y, o in ((73.6, .2), (73.7, 1.5), (74.6, 2.2), (80.4, 2.4), (81.4, 1.7), (81.5, .2))]), BELT, LEATHER, "hips", rough=.35, share=.8, fixed=True)
def frame(n): n = n / np.linalg.norm(n); u = np.cross(V(0, 1, 0), n); u /= np.linalg.norm(u); return np.stack([u, n, np.cross(u, n)], 1)
def disc(p, n, prof, c, kind=METAL, metal=.35, rough=.22, bone="hips", share=.3, seg=40, squash=(1.0, 1.0), fixed=False): f.add(turned(p, [(h * S, r * S) for h, r in prof], frame(n), seg, squash=squash), c, kind, bone, rough=rough, metal=metal, share=share, fixed=fixed)
p0, n0 = skin(0, 78.6, 2.4); n0 = V(1, .02, 0)
disc(p0, n0, [(-1.6, 9.0), (-.6, 10.0), (1.0, 9.9), (1.9, 8.9), (1.9, 7.4), (1.2, 6.9)], YEL, share=.7); disc(p0, n0, [(.4, 7.2), (1.5, 7.1), (1.9, 5.2), (2.0, .2)], ENAMEL, LEATHER, 0, .12, share=.4, fixed=True)
Q = frame(n0); star = lambda r0, h: [p0 + (Q[:, 1] * h + Q[:, 0] * np.sin(a) * r + Q[:, 2] * np.cos(a) * r * np.sign(Q[1, 2])) * S for a, r in ((i * np.pi / 5, r0 if i % 2 == 0 else r0 * .44) for i in range(10))]
f.add(grid([star(.2, 3.5), star(5.6, 2.5), star(5.7, 1.4)]), YEL * V(1.0, 1.25, 2.6), METAL, "hips", rough=.2, metal=.5, share=.3, fixed=True)
for k in (1, -1): p, n = skin(.86 * k, 78.0, 2.3); disc(p, n, [(-.8, 3.0), (.2, 3.7), (1.2, 3.3), (1.7, .3)], YEL, share=.25, seg=24)
f.add(tube([at(1, 48, 0), at(1.4, 43, 0), at(1, 37, 0)], np.array([7.8, 6.5, 6.4]) * S, n=26, m=14), SKIN_ * .92, SKIN, "neck", rough=.5, share=.3)

# ---- a face that has never given a discount
def face(P, N): r = np.exp(-((P[:, 1] - Y(33.4)) / .024) ** 2) * np.exp(-((np.abs(P[:, 2]) - 9.2 * S) / .044) ** 2) * smooth(.05, .13, P[:, 0]) * .40; return SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.70, .05, .05))
SK = [(9, -5, 5, 6), (12, -10.6, 9, 11.4), (18, -13.4, 12.2, 14.2), (25, -13.6, 13.2, 15.0), (30, -12.4, 13.4, 14.9), (35, -9.8, 13.0, 13.8), (39.4, -6.4, 11.8, 11.4), (43, -2.4, 9.8, 7.8), (45, .6, 7.2, 4.2)]
nose = [tube([at(12.0, 26.4, 0), at(13.9, 30, 0), at(15.2, 32.4, 0)], np.array([1.7, 2.0, 2.8]) * S, n=16, m=12)] + [ball(at(13.7, 33.0, 2.5 * k), V(1.8, 1.5, 1.8) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.15)] + [ball(at(-.6, 30, 15.0 * k), V(1.6, 4.0, 2.4) * S, rot((0, 1, 0), 24 * k), n=20) for k in (1, -1)] + [ball(at(8.6, 33.4, 8.8 * k), V(3.4, 3.2, 3.8) * S, n=20) for k in (1, -1)] + nose, voxel=.0066, soft=3), face, SKIN, "head", rough=.48, share=1.8)
for k in (1, -1):
    f.add(ball(at(.6, 36.8, 16.4 * k), V(1, 1, 1) * 2.7 * S, n=20), YEL, METAL, "head", rough=.18, metal=.35, share=.35)
    n = V(1, .02, .16 * k); n /= np.linalg.norm(n); e = at(9.9, 27.0, 6.2 * k); f.eye(e, 3.8 * S, n, (.17, .105, .060), wide=1.0)
    for lo, hi, ang, slant, tone in ((6, 74, 6, -7, LID), (6, 50, 190, 0, SKIN_ * .96)):          # heavy lids, in Sunday's colour
        ln = rot((1, 0, 0), slant * k) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); M3 = np.stack([u, ln, np.cross(u, ln)], 1); f.add(turned(e, [(np.cos(q) * 4.2 * S, np.sin(q) * 4.2 * S) for q in a] + [(np.cos(a[-1]) * 3.7 * S, 3.85 * S * np.sin(a[-1]))], M3, 30), tone, SKIN, "head", rough=.45, share=.7)
        if ang < 90: f.add(tube([e + (ln * np.cos(a[-1]) * 4.3 + M3 @ V(np.cos(w), 0, np.sin(w)) * 4.4 * np.sin(a[-1])) * S for w in np.linspace(-1.55, 1.55, 15)], np.interp(np.linspace(-1, 1, 15), [-1, 0, 1], [.28, .55, .28]) * S, n=8, m=30), V(.02, .012, .02), HAIR, "head", rough=.7, share=.35)
    up = 1.8 if k < 0 else 0          # one eyebrow already knows the answer
    f.add(clay([tube([at(14.0, 21.6 - up * .4, 2.6 * k), at(13.6, 19.8 - up, 6.4 * k), at(11.0, 21.2 - up * .8, 11.2 * k)], np.array([1.0, 1.25, .45]) * S, n=12, m=18)], voxel=.005, soft=1), V(.03, .018, .022), HAIR, "head", rough=.8, share=.4)
def on_face(y, z, off=0.0): w, fr, b = (np.interp(y, [r[0] for r in SK], [r[i] for r in SK]) for i in (3, 2, 1)); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.15) ** (1 / 2.15) + off, y, z)
zs = np.linspace(-1, 1, 25); lift = lambda t: -.9 * max(0, -t); top = lambda t: 37.2 - 1.2 * t * t + lift(t); bot = lambda t: 40.8 - 4.8 * t * t + lift(t) if abs(t) < 1 else top(t); W_ = 6.8
def patch(lo, hi, off, thick=.8): return grid([[on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off) for k in np.linspace(0, 1, 7)] + [on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off - thick) for k in np.linspace(1, 0, 7)] for t in zs * .985])
f.add(patch(top, bot, .35), V(.14, .015, .03), SKIN, "head", rough=.5, share=.5, fixed=True); f.add(patch(lambda t: top(t) + .1, lambda t: top(t) + (bot(t) - top(t)) * .60, .75), V(.93, .90, .84), STONE, "head", rough=.15, share=.4, fixed=True)
for lip, o, w_ in ((top, -.2, [.65, .55, .30]), (bot, .25, [.85, .65, .30])): f.add(tube([on_face(lip(t) + o, t * W_, .42) for t in zs], np.interp(np.abs(zs), [0, .75, 1], w_) * S, n=10, m=36), LIP, SKIN, "head", rough=.42, share=.35)

# ---- her mother's best cloth: round the head, and down the back. Its eyes look at everybody
def eyes_on(surf, L, bone, share=.10):
    """Rings printed on the cloth. surf(a, b): a point and which way is out; L: a, b, size."""
    for a, b, r in L:
        p, n = surf(a, b); Q = frame(n)
        for lo, hi, h, c in ((.62, 1.0, .12, YEL), (.28, .66, .17, BLUE), (0.02, .31, .22, WHITE)):
            rings = []
            for q in np.linspace(lo, hi, 3): rings.append([on_cloth(surf, a, b, Q, q * r, w, h) for w in np.arange(24) * 2 * np.pi / 24])
            f.add(grid(rings + [[x - n * .010 for x in rings[-1]]]), c, CLOTH, bone, rough=.8, share=share, fixed=True)
def on_cloth(surf, a, b, Q, r, w, h):
    """Walk r from the middle of the ring over the cloth, then stand h above it."""
    p, n = surf(a, b); goal = p + (Q[:, 0] * np.cos(w) + Q[:, 2] * np.sin(w)) * r * S; da = db = 0.0
    for _ in range(3): x, m = surf(a + da, b + db); ga = (surf(a + da + .01, b + db)[0] - x) / .01; gb = (surf(a + da, b + db + .01)[0] - x) / .01; d = goal - x; da += (d @ ga) / (ga @ ga); db += (d @ gb) / (gb @ gb)
    x, m = surf(a + da, b + db); return x + m * h * S
M = rot((0, 0, 1), 11); c0 = at(-.4, 20.4, 0); PR = [(-3.4, 14.2), (-1.6, 15.9), (2, 16.8), (6.4, 16.2), (10.4, 13.2), (13.4, 7.8), (14.8, 1.5)]; PS = spline([(h, r, 0) for h, r in PR], 120)
f.add(clay([turned(c0, [(h * S, r * S) for h, r in PR], M, 60, squash=(.97, 1.0))], voxel=.0072, soft=3, shape=lambda P, N: P + N * (.0035 * np.sin(P[:, 1] * 95 + 30 * P[:, 2] + 3 * noise(P, 5, 5)) + .002 * noise(P, 14, 2))[:, None]), cloth_of(CLOTH_), CLOTH, "head", rough=.75, share=1.2)
def wrap(a, h):
    k = np.interp(h, PS[:, 0], PS[:, 1]); d = (np.interp(h + .3, PS[:, 0], PS[:, 1]) - np.interp(h - .3, PS[:, 0], PS[:, 1])) / .6; n = M @ V(np.cos(a) * .97, -d, np.sin(a)); n /= np.linalg.norm(n); return c0 + M @ V(k * .97 * np.cos(a), h, k * np.sin(a)) * S + n * .35 * S, n
eyes_on(wrap, [(.62, 5.4, 3.5), (-.12, 7.4, 3.5), (1.25, 1.6, 2.4), (-1.35, 2.4, 2.5), (2.2, 5.0, 3.4), (3.5, 5.4, 3.5), (4.5, 3.2, 2.8)], "head", .07)
kn = at(5.4, 11.4, -10.4); f.add(ball(kn + V(.012, .004, -.012), V(1, 1, 1) * 3.6 * S, n=22), YEL, METAL, "head", rough=.2, metal=.35, share=.35)
for a_, w1, w2, w3, L_, bk in ((60, 3.0, 7.4, 5.6, 15.5, -.55), (6, 3.0, 6.8, 4.8, 16.5, -.75)):          # two ends that stand up for themselves
    d = V(bk, np.sin(np.radians(a_)), -np.cos(np.radians(a_))); d /= np.linalg.norm(d); u = np.cross(d, V(1, 0, 0)); u /= np.linalg.norm(u); v = np.cross(d, u); kb = kn + V(-.03, 0, 0)
    f.add(clay([grid([[kb + (d * L_ * t + (u * np.cos(q) * wd + v * np.sin(q) * (1.7 + 1.3 * np.sin(np.pi * t)) + v * .9 * np.sin(2.5 * np.cos(q)) * t)) * S for q in np.arange(24) * 2 * np.pi / 24] for t, wd in zip(np.linspace(0, 1, 10), np.interp(np.linspace(0, 1, 10), [0, .15, .55, .92, 1], [1.4, w1, w2, w3, .8]))])], voxel=.0062, soft=2), cloth_of(CLOTH_ * V(1.05, 1.1, 1)), CLOTH, "hair", rough=.75, share=.5)
# the cape: tied at the shoulders, wide enough for two
CY = [44.6, 47, 52, 60, 70, 80, 90, 100.6]; CW = [12.5, 15.5, 18.6, 21.6, 24.4, 26.4, 28.2, 29.2]; CD = [8.5, 13.0, 17.4, 20.2, 23.2, 25.4, 26.6, 27.4]
def cape(u, y):
    w, d = np.interp(y, CY, CW), np.interp(y, CY, CD); g = smooth(48, 96, y); x = -d * max(.02, 1 - (.93 * abs(u)) ** 3.2) ** .42 - 1.3 * g * np.cos(u * 10.5) + (1 - g) * 3.2 * u * u; return at(x, y - 6.0 * abs(u) ** 7 * float(smooth(80, 101, y)) + 1.6 * np.cos(u * 7) * float(smooth(88, 101, y)), w * u)
def cape_n(u, y): p = cape(u, y); a = cape(u + .02, y) - cape(u - .02, y); b = cape(u, y - .5) - cape(u, y + .5); n = np.cross(a, b); n /= np.linalg.norm(n); n = n if n[0] < .3 else -n; return p, n
def hang(P): y = 116 - P[:, 1] / S; a = smooth(46, 51, y); b = smooth(55, 68, y); c = smooth(70, 84, y); return {"chest": 1 - a, "cape1": a * (1 - b), "cape2": a * b * (1 - c), "cape3": a * b * c}
US = np.linspace(-1, 1, 46); rows = []
for y in np.concatenate([[44.6], np.linspace(45.4, 100.4, 30)]): pn = [cape_n(u, y) for u in US]; rows.append([p + n * .5 * S for p, n in pn] + [p - n * .5 * S for p, n in pn[::-1]])
f.add(grid(rows), lambda P, N: np.where((N[:, 0] > .15)[:, None], LINING, CLOTH_) * (1 + .06 * noise(P, 7, 2)[:, None]), CLOTH, hang, rough=.75, share=1.6)
eyes_on(lambda u, y: (cape_n(u, y)[0] + cape_n(u, y)[1] * .55 * S, cape_n(u, y)[1]), [(-.66, 90, 5.4), (.66, 90, 5.4), (0, 86, 5.4), (-.52, 70, 4.9), (.52, 70, 4.9), (0, 57, 4.4)], hang, .10)
for k in (1, -1): f.add(ball(at(3.4, 46.2, 13.4 * k), V(2.0, 2.0, 2.0) * S, n=18), YEL, METAL, "chest", rough=.2, metal=.35, share=.2); f.add(clay([tube([at(3.0, 46.2, 13.0 * k), at(-2, 44.6, 14.2 * k), at(-7.4, 46.4, 13.0 * k)], np.array([1.6, 2.4, 2.6]) * S, n=14, m=14)], voxel=.006, soft=1), cloth_of(CLOTH_), CLOTH, "chest", rough=.75, share=.2)

# ---- arms that carry bales on weekdays
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 4.2 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .17); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    mid = a_ * .5 + e * .5; f.add(clay([tube([a_ + V(0, .004, -.055 * z), a_ + V(0, -.010, .004 * z), mid + V(.006, 0, .004 * z), e, e * .62 + w * .38, w - d * .4 * S, w + d * 1.6 * S], R_([6.0, 8.2, 7.4, 6.2, 7.0, 4.6, 4.4]), n=28, m=48), ball(mid + V(.030, .012, .006 * z), V(4.6, 6.2, 4.8) * S, n=20), ball(a_ + V(0, .006, .012 * z), V(7.4, 7.2, 6.4) * S, n=22)], voxel=.0076, soft=3), lambda P, N: SKIN_ * (1 + .06 * noise(P, 12, 1)[:, None]), SKIN, arm, rough=.46, share=1.1, shade=.6, moves=True)
    f.add(tube([w - d * 1.6 * S + (np.cos(t) * u + np.sin(t) * c_) * 5.0 * S for t in np.arange(18) * 2 * np.pi / 18], [1.35 * S] * 18, n=12, m=36, closed=True), YEL, METAL, "fore_" + q, rough=.2, metal=.35, share=.4, moves=True)
    fist = [tube([w - d * 1.4 * S, w + d * 1.6 * S], R_([4.2, 4.5]), n=18, m=8), ball(h, R_((5.0, 4.9, 3.6)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * 1.0 + u * 2.6 * o_) * S, h + (d * 5.6 * l_ + u * 2.65 * o_ - c_ * .2) * S, h + (d * 7.2 * l_ + u * 2.55 * o_ + c_ * 2.8) * S, h + (d * 4.6 * l_ + u * 2.45 * o_ + c_ * 4.9) * S], R_([1.62, 1.80, 1.62, 1.30]), n=12, m=20))
    fist.append(tube([h + (u * 3.4 - d * 2.0 + c_ * 1.4) * S, h + (u * 5.4 + d * 1.6 + c_ * 3.8) * S, h + (u * 2.8 + d * 4.4 + c_ * 5.8) * S], R_([2.0, 1.9, 1.5]), n=12, m=16)); f.add(clay(fist, voxel=.0056, soft=2), lambda P, N: SKIN_ * 1.03 * (1 + .06 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.48, share=1.0, shade=.6, moves=True)

# ---- legs like bridge posts, white boots with red laces
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 11 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(88), Y(95), P[:, 1]), "shin_" + q: smooth(Y(88), Y(95), P[:, 1])}
    f.add(clay([tube([X(0, 77, -1.4), X(.8, 85), X(1.0, 92), X(.2, 99)], np.array([9.4, 9.2, 7.6, 7.0]) * S, n=26, m=30), ball(X(4.6, 91.6), V(3.4, 3.2, 4.2) * S, n=16)], voxel=.0078, soft=3), lambda P, N: SKIN_ * (1 + .06 * noise(P, 12, 1)[:, None]), SKIN, leg, rough=.48, share=.7, shade=.7)
    def boot(P, q=q): t = smooth(Y(104), Y(109), P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    f.add(clay([tube([X(0, 95), X(.4, 100), X(-.2, 106), X(.6, 110.4)], np.array([8.2, 8.5, 7.8, 8.2]) * S, n=28, m=20), ball(X(5.4, 111.2), V(10.4, 5.6, 8.4) * S, n=30), ball(X(-2.4, 111.6), V(7.4, 4.9, 7.8) * S, n=20)], voxel=.0076, soft=3, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .004), P[:, 2]], 1)), lambda P, N: BOOT * (1 + .05 * noise(P, 9, 1)[:, None]), LEATHER, boot, rough=.26, share=.9, shade=.7)
    f.add(turned(X(.1, 94.8), [(-1.0 * S, 7.9 * S), (-.7 * S, 9.0 * S), (.9 * S, 9.0 * S), (1.2 * S, 7.9 * S), (.4 * S, 6.6 * S)], None, 32), LACE, LEATHER, "shin_" + q, rough=.35, share=.25)
    for i, y in enumerate((98.4, 101.4, 104.4, 107.4)):
        fx = np.interp(y, [95, 100, 106, 108], [8.4, 9.0, 8.4, 9.6]); [f.add(tube([X(fx - 1.0, y - .9 * s_, -3.9), X(fx + .5, y, 0), X(fx - 1.0, y + .9 * s_, 3.9)], [.55 * S] * 3, n=8, m=12), LACE, CLOTH, boot, rough=.7, share=.12, shade=.7) for s_ in (1, -1)]
    ring = [(-9.4, 0), (-7.6, 5.4), (-2, 7.8), (5, 8.2), (12, 6.2), (15.4, 0), (12, -6.2), (5, -8.2), (-2, -7.8), (-7.6, -5.4)]; f.add(tube([X(x, 114, dz) for x, dz in ring], [.9 * S] * 10, n=8, m=44, closed=True), LACE, LEATHER, "foot_" + q, rough=.35, share=.35, shade=.7)
print("built bea", f.build(os.path.join(ARGS[0], "bea.bin")), flush=True)

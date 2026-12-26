"""Aurelia, who reads the weather (Iquitos). Measured off review/reference/aurelia.   tools/build_models.sh sculpted aurelia
blender -b --factory-startup --python-exit-code 1 --python tools/blender/aurelia.py -- <folder> [bare]      bare: without umbrella and cloud, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.70 / 119.0
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from her middle, height in the drawing, to her right
Y = lambda y: (116 - y) * S
SKIN_, LIP, COAT_, COLLAR, HAIR_, BOOT, CUFF, YEL, WOOD_, VIOLET, WATER, DROP, CLOUDY, LEAD = V(.50, .300, .185), V(.46, .185, .135), V(.88, .66, .040), V(.92, .74, .20), V(.085, .044, .055), V(.66, .050, .032), V(.86, .16, .09), V(.90, .60, .14), V(.36, .19, .085), V(.30, .060, .42), V(.18, .58, .82), V(.22, .62, .86), V(.80, .84, .93), V(.72, .05, .035)

J = dict(root=V(0, 0, 0), hips=at(0, 80, 0), spine=at(0, 70, 0), chest=at(0, 58, 0), neck=at(0, 46, 0), head=at(1, 42, 0), cape1=at(-8, 50, 0), cape2=at(-9, 60, 0), cape3=at(-9, 70, 0), skirt_f=at(8, 76, 0), skirt_b=at(-8, 76, 0), skirt_r=at(0, 76, 10), skirt_l=at(0, 76, -10), hair=at(-6, 24, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 50, 11.6 * z), "fore_" + q: at(-1.5, 61.4, 22 * z), "hand_" + q: at(1, 73.6, 29.6 * z), "leg_" + q: at(0, 82, 8 * z), "shin_" + q: at(.6, 93, 8 * z), "foot_" + q: at(0, 108, 8 * z)})
J["prop"] = at(2.4, 78.6, 31.4); J["lead2"] = at(2, 78.6, -31) + V(.02, .16, -.05); J["cloud"] = at(2, 78.6, -31) + V(.05, .74, -.16)
f = Figure(J, dict(skirt_r="hips", skirt_l="hips", lead2="hand_l", cloud="lead2"))
def cloth_of(c, k=.08, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])

# ---- the coat: a bell with somebody in it. Its lower half swings by itself, front, back and sides
BELL = [(43.6, -5, 4.6, 6), (46, -7.6, 6.8, 11), (51, -9, 8.8, 13.4), (58, -11, 11, 15), (66, -14, 13.4, 17.6), (75, -17.6, 17, 20.8), (84, -20.6, 20.4, 23.8), (89, -20.4, 20.4, 24)]
def coat_bones(P):
    a = smooth(Y(68), Y(59), P[:, 1]); low = smooth(Y(74), Y(84), P[:, 1]); b = (1 - a) * smooth(Y(66), Y(75), P[:, 1]); t = np.arctan2(P[:, 2], P[:, 0]); c, s = np.cos(t), np.sin(t); m = np.abs(c) + np.abs(s)
    return {"chest": a, "spine": (1 - a) - b, "hips": b * (1 - low), "skirt_f": b * low * np.maximum(c, 0) / m, "skirt_b": b * low * np.maximum(-c, 0) / m, "skirt_r": b * low * np.maximum(s, 0) / m, "skirt_l": b * low * np.maximum(-s, 0) / m}
def folds_(P, N): t = np.arctan2(P[:, 2], P[:, 0]); return P + N * ((.011 * np.cos(t * 9 + .7 * np.sin(3 * t)) - .002) * smooth(Y(62), Y(86), P[:, 1]) + .002 * noise(P, 9, 3))[:, None]
def coat_paint(P, N): t = np.arctan2(P[:, 2], P[:, 0]); c = cloth_of(COAT_, .02, 3)(P, N); edge = (np.abs(t + .02) < .012 / np.maximum(.05, np.hypot(P[:, 0], P[:, 2]))) & (P[:, 0] > 0); under = (N[:, 1] < -.75) & (P[:, 1] < Y(84)); return np.where(edge[:, None], c * .55, np.where(under[:, None], c * .35, c))
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BELL], 2.15)], voxel=.0082, soft=3, shape=folds_), coat_paint, LEATHER, coat_bones, rough=.28, share=2.2)
def front(y, z, off=0.0): fr, w = (np.interp(y, [r[0] for r in BELL], [r[i] for r in BELL]) for i in (2, 3)); return at(fr * max(0, 1 - abs(z / w) ** 2.15) ** (1 / 2.15) + off, y, z)
f.add(tube([at(9.4 * np.cos(a) + .4, 47.4 + 1.8 * np.cos(a) + (1.8 * np.exp(-(a / .5) ** 2) if a < np.pi else 1.8 * np.exp(-((a - 2 * np.pi) / .5) ** 2)), 12.4 * np.sin(a)) for a in np.arange(28) * 2 * np.pi / 28], np.interp(np.abs(np.arange(28) - 14) / 14, [0, .8, 1], [3.5, 3.7, 2.4]) * S, n=16, m=70, closed=True), cloth_of(COLLAR, .02, 3), LEATHER, "chest", rough=.3, share=.9)
for y in (59.5, 68.5, 77.5): p = front(y, -3.4, .6); f.add(turned(p, [(-.006, .010), (-.004, .027), (.008, .028), (.012, .020), (.008, .003)], np.stack([V(0, 0, 1), V(.98, .16, 0) / np.hypot(.98, .16), np.cross(V(0, 0, 1), V(.98, .16, 0) / np.hypot(.98, .16))], 1), 20), BOOT * 1.2, LEATHER, coat_bones, rough=.2, share=.5)
rows = [[front(y + .10 * abs(z), -15.4 + z, o) for z in np.linspace(-4.4, 4.4, 9)] for y, o in ((72, .4), (72.2, 1.5), (74, 1.7), (77.6, 2.0), (80, 1.6), (80.4, .4))]; f.add(grid([r + [p - V(.03, 0, 0) for p in r[::-1]] for r in rows]), cloth_of(COLLAR, .02, 3), LEATHER, coat_bones, rough=.3, share=.45)
# ---- a barometer on a chain. It says rain
bp_ = front(65.5, 5.0, 2.0); n = V(.97, .20, .14); n /= np.linalg.norm(n); u = np.cross(V(0, 1, 0), n); u /= np.linalg.norm(u); Q = np.stack([u, n, np.cross(u, n)], 1)
f.add(turned(bp_, [(-.018, .050), (-.014, .076), (.010, .080), (.020, .074), (.016, .060)], Q, 40), YEL, METAL, "chest", rough=.2, metal=.8, share=.6); f.add(turned(bp_, [(.004, .062), (.0215, .061), (.0220, .002)], Q, 36), V(.92, .89, .80), STONE, "chest", rough=.4, share=.35, fixed=True)
up_ = Q[:, 2] if Q[:, 2][1] > 0 else -Q[:, 2]; rt = np.cross(up_, n); f.add(grid([[bp_ + n * .0245 + (up_ * np.sin(a) + rt * np.cos(a)) * r for a in np.linspace(1.75, 3.0, 9)] + [bp_ + n * .016 + (up_ * np.sin(a) + rt * np.cos(a)) * r for a in np.linspace(3.0, 1.75, 9)] for r in (.012, .030, .054)]), WATER, STONE, "chest", rough=.4, share=.2, fixed=True); d_ = up_ * np.sin(2.35) + rt * np.cos(2.35); f.add(tube([bp_ + n * .028 - d_ * .016, bp_ + n * .028 + d_ * .050], [.0075, .003], n=8, m=6), LEAD, METAL, "chest", rough=.3, share=.12)
for z0, z1 in ((9.6, 6.6), (-6.4, 3.6)): f.add(tube([front(51.5, z0, 1.6), front(56, z0 * .6 + z1 * .4, 1.3), front(60.6, z1, 1.4)], [.0062] * 3, n=8, m=40, around=lambda k, a: 1 + .5 * np.sin(k * 130) * np.ones_like(a)), YEL * .8, METAL, "chest", rough=.25, metal=.8, share=.2)
f.add(tube([at(1, 48.4, 0), at(1, 44, 0), at(1, 38, 0)], np.array([5.6, 4.7, 4.9]) * S, n=24, m=14), SKIN_ * .92, SKIN, "neck", rough=.55, share=.3)

# ---- a face made for good news, reading out the other kind
UP = 2.6                                             # the drawing's face, a little lower than Zoraida's
def face(P, N): r = np.exp(-((P[:, 1] - Y(34.8)) / .024) ** 2) * np.exp(-((np.abs(P[:, 2]) - 8.8 * S) / .044) ** 2) * smooth(.05, .13, P[:, 0]) * .45; return SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.60, .02, 0))
SK = [(9, -5, 5, 6), (12, -10, 9, 11.6), (17.6, -12.6, 12.0, 14.4), (24.4, -12.6, 13.0, 15.0), (30.4, -11.4, 13.2, 14.6), (35.4, -9.0, 12.8, 13.4), (39.8, -6.0, 11.6, 10.8), (43.4, -2.4, 9.6, 7.2), (45.4, .6, 7.0, 3.8)]
nose = [tube([at(11.8, 27.4, 0), at(13.9, 31, 0), at(15.6, 33.4, 0)], np.array([1.5, 1.8, 2.6]) * S, n=16, m=12)] + [ball(at(13.8, 34.2, 2.2 * k), V(1.7, 1.45, 1.6) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.15)] + [ball(at(8.4, 34.8, 8.4 * k), V(3.4, 3.4, 3.8) * S, n=20) for k in (1, -1)] + nose, voxel=.0066, soft=3), face, SKIN, "head", rough=.5, share=1.7)
for k in (1, -1):
    n = V(1, .03, .15 * k); n /= np.linalg.norm(n); e = at(9.6, 28.6, 6.3 * k); f.eye(e, 4.1 * S, n, (.21, .13, .070), wide=.90)
    for lo, hi, ang, slant, tone in ((6, 54, 12, 5, .90), (6, 44, 190, -5, .96)):          # wide open: nineteen years, and every day it is news
        ln = rot((1, 0, 0), slant * k) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); M3 = np.stack([u, ln, np.cross(u, ln)], 1); f.add(turned(e, [(np.cos(q) * 4.55 * S, np.sin(q) * 4.55 * S) for q in a] + [(np.cos(a[-1]) * 3.9 * S, 4.15 * S * np.sin(a[-1]) * 1.08)], M3, 30), SKIN_ * tone, SKIN, "head", rough=.5, share=.7)
        if ang < 90: f.add(tube([e + (ln * np.cos(a[-1]) * 4.65 + M3 @ V(np.cos(w), 0, np.sin(w)) * 4.75 * np.sin(a[-1])) * S for w in np.linspace(-1.5, 1.5, 15)], np.interp(np.linspace(-1, 1, 15), [-1, 0, 1], [.28, .55, .28]) * S, n=8, m=30), V(.02, .012, .02), HAIR, "head", rough=.7, share=.35)
    f.add(clay([tube([at(13.6, 22.2, 2.6 * k), at(13.2, 19.2, 6.4 * k), at(10.6, 21.0, 11.4 * k)], np.array([.75, 1.2, .5]) * S, n=12, m=18)], voxel=.005, soft=1), HAIR_ * .8, HAIR, "head", rough=.8, share=.4)
    f.add(tube([e + V(.052, 0, 0) + (V(0, 1, 0) * np.sin(a) + V(-.15 * k, 0, 1) * np.cos(a)) * 5.3 * S for a in np.arange(24) * 2 * np.pi / 24], [.0062] * 24, n=7, m=44, closed=True), YEL * .9, METAL, "head", rough=.2, metal=.8, share=1.0)
    f.add(ball(at(1, 38.4, 14.6 * k), V(1, 1, 1) * .9 * S, n=12), YEL, METAL, "head", rough=.2, metal=.85, share=.12); f.add(turned(at(1.2, 43.4, 14.8 * k), [(-2.9 * S, .3 * S), (-2.4 * S, 1.5 * S), (-1.2 * S, 2.1 * S), (.4 * S, 1.8 * S), (2.4 * S, .9 * S), (4.0 * S, .25 * S)], None, 24), DROP, GLASS, "head", rough=.06, share=.35)
f.add(tube([at(14.1, 28.2, 1.7), at(15.0, 27.4, 0), at(14.1, 28.2, -1.7)], [.0062] * 3, n=8, m=14), YEL * .9, METAL, "head", rough=.2, metal=.8, share=.12)
def on_face(y, z, off=0.0): w = np.interp(y, [30.4, 35.4, 39.8, 43.4], [14.6, 13.4, 10.8, 7.2]); fr = np.interp(y, [30.4, 35.4, 39.8, 43.4], [13.2, 12.8, 11.6, 9.6]); b = np.interp(y, [30.4, 35.4, 39.8, 43.4], [-11.4, -9, -6, -2.4]); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.15) ** (1 / 2.15) + off, y, z)
zs = np.linspace(-1, 1, 25); top = lambda t: 38.0 - 1.4 * t * t; bot = lambda t: 41.6 - 5.0 * t * t if abs(t) < 1 else top(t); W_ = 6.4
def patch(lo, hi, off, thick=.8): return grid([[on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off) for k in np.linspace(0, 1, 7)] + [on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off - thick) for k in np.linspace(1, 0, 7)] for t in zs * .985])
f.add(patch(top, bot, .35), V(.16, .015, .03), SKIN, "head", rough=.5, share=.5, fixed=True); f.add(patch(lambda t: top(t) + .1, lambda t: top(t) + (bot(t) - top(t)) * .52, .75), V(.93, .90, .84), STONE, "head", rough=.15, share=.4, fixed=True)
for lip, o, w_ in ((top, -.2, [.60, .50, .30]), (bot, .25, [.80, .60, .30])): f.add(tube([on_face(lip(t) + o, t * W_, .42) for t in zs], np.interp(np.abs(zs), [0, .75, 1], w_) * S, n=10, m=36), LIP, SKIN, "head", rough=.45, share=.35)

# ---- hair like a storm front: big curls, and small ones on them
CURL = [(-8, 34, 17, 12.4), (-7, 34, -17, 12.4), (-5, 21, 21.6, 12), (-5, 21, -21.6, 12), (-3, 10.6, 13.4, 12.4), (-3, 10.6, -13.4, 12.4), (-1.5, 6.4, 0, 11.6), (6.4, 11.0, 8.0, 8.0), (6.4, 11.0, -8.0, 8.0), (9.0, 11.0, 0, 7.4), (3.0, 17.6, 15.6, 7.2), (3.0, 17.6, -15.6, 7.2), (0, 29, 18.6, 7.6), (0, 29, -18.6, 7.6), (-19, 20, 9, 12.4), (-19, 20, -9, 12.4), (-15, 9, 0, 12.4), (-19, 33, 8, 12.4), (-19, 33, -8, 12.4), (-12, 24, 0, 16)]
def curls(P, N):
    a = P / S; g = np.sin(a[:, 0] * 1.05 + 1.5 * np.sin(a[:, 1] * .42)) * np.sin(a[:, 1] * 1.0 + 1.4 * np.sin(a[:, 2] * .45)) * np.sin(a[:, 2] * 1.05 + 1.3 * np.sin(a[:, 0] * .4)); return P + N * (.0135 * g)[:, None]
def hair_paint(P, N): a = P / S; g = np.sin(a[:, 0] * 1.05 + 1.5 * np.sin(a[:, 1] * .42)) * np.sin(a[:, 1] * 1.0 + 1.4 * np.sin(a[:, 2] * .45)) * np.sin(a[:, 2] * 1.05 + 1.3 * np.sin(a[:, 0] * .4)); return HAIR_ * (1 + .75 * g)[:, None] * (1 + V(.35, .08, .22) * smooth(.2, .9, N[:, 1])[:, None])
f.add(clay([ball(at(*c[:3]), V(1, 1, 1) * c[3] * S, n=26) for c in CURL], voxel=.0088, soft=3, shape=curls), hair_paint, HAIR, "hair", rough=.80, share=2.6)

# ---- wide sleeves, small hands
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 3.4 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .16); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .008, -.05 * z), a_ + V(0, -.004, 0), a_ * .5 + e * .5, e, e * .5 + w * .5, w - d * 1.2 * S], R_([5.0, 6.4, 6.0, 5.9, 6.1, 6.7]), n=28, m=46)], voxel=.0078, soft=2, shape=lambda P, N, e=e: P + N * (.005 * np.sin((P[:, 1] + .4 * P[:, 2] * z) * 95) * np.exp(-(np.linalg.norm(P - e, axis=1) / .10) ** 2))[:, None]), cloth_of(COAT_, .02, 3), LEATHER, arm, rough=.28, share=1.1, shade=.6, moves=True)
    f.add(tube([w - d * 1.3 * S + (np.cos(t) * u + np.sin(t) * c_) * 6.3 * S for t in np.arange(18) * 2 * np.pi / 18], [1.0 * S] * 18, n=10, m=36, closed=True), cloth_of(COLLAR, .02, 3), LEATHER, "fore_" + q, rough=.3, share=.3, moves=True); f.add(tube([w - d * 3.4 * S, w + d * 1.2 * S], R_([3.1, 3.1]), n=18, m=8), SKIN_, SKIN, "fore_" + q, rough=.5, share=.2, moves=True)
    fist = [tube([w - d * 1.0 * S, w + d * 1.4 * S], R_([3.0, 3.3]), n=18, m=8), ball(h, R_((3.8, 3.8, 2.7)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * .8 + u * 1.95 * o_) * S, h + (d * 4.8 * l_ + u * 2.0 * o_ - c_ * .3) * S, h + (d * 7.0 * l_ + u * 1.95 * o_ + c_ * 1.9) * S, h + (d * 6.0 * l_ + u * 1.85 * o_ + c_ * 4.3) * S], R_([1.18, 1.30, 1.18, .95]), n=12, m=20))
    fist.append(tube([h + (u * 2.6 - d * 1.7 + c_ * 1.0) * S, h + (u * 4.8 + d * .8 + c_ * 2.7) * S, h + (u * 3.7 + d * 3.6 + c_ * 4.2) * S], R_([1.55, 1.45, 1.15]), n=12, m=16)); f.add(clay(fist, voxel=.0050, soft=2), lambda P, N: SKIN_ * 1.03 * (1 + .06 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.5, share=1.0, shade=.6, moves=True)

# ---- bare knees, red boots
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 8 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(89), Y(95), P[:, 1]), "shin_" + q: smooth(Y(89), Y(95), P[:, 1])}
    f.add(clay([tube([X(0, 78, -.6), X(.6, 87), X(1.0, 93), X(.2, 102)], np.array([6.0, 5.0, 4.4, 4.2]) * S, n=24, m=30), ball(X(3.2, 93), V(2.0, 2.4, 2.8) * S, n=14)], voxel=.0072, soft=2), lambda P, N: SKIN_ * (1 + .06 * noise(P, 12, 1)[:, None]), SKIN, leg, rough=.5, share=.6, shade=.7)
    def boot(P, q=q): t = smooth(Y(104), Y(109), P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    f.add(clay([tube([X(-.2, 99), X(-.4, 106), X(.6, 110.4)], np.array([6.9, 7.1, 7.4]) * S, n=26, m=16), ball(X(5.6, 111.2), V(10.8, 5.6, 7.4) * S, n=30), ball(X(-2.4, 111.6), V(6.6, 4.9, 6.9) * S, n=20)], voxel=.0075, soft=3, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .004), P[:, 2]], 1)), lambda P, N: BOOT * (1 + .06 * noise(P, 9, 1)[:, None]), LEATHER, boot, rough=.12, share=.9, shade=.7)
    f.add(turned(X(-.2, 98.6), [(-1.5 * S, 6.7 * S), (-1.1 * S, 7.9 * S), (1.1 * S, 7.9 * S), (1.5 * S, 6.7 * S), (.2 * S, 5.2 * S)], None, 32), CUFF, LEATHER, "shin_" + q, rough=.2, share=.3); ring = [(-8.6, 0), (-7.2, 4.8), (-2, 7.0), (5, 7.3), (12, 5.6), (15.8, 0), (12, -5.6), (5, -7.3), (-2, -7.0), (-7.2, -4.8)]; f.add(tube([X(x, 114, dz) for x, dz in ring], [.8 * S] * 10, n=8, m=44, closed=True), CUFF, LEATHER, "foot_" + q, rough=.3, share=.35, shade=.7)

if not BARE:
    p = J["prop"]; g = lambda x, y, z=0.0: p + V(x, y, z)          # the umbrella, the wrong way round, half full: evidence
    f.add(tube([g(0, -.22), g(0, .2), g(0, .34), g(0, .58)], [.013, .013, .013, .011], n=12, m=20), WOOD_, WOOD, "prop", rough=.45, share=.4, moves=True); f.add(tube([g(.052 - .052 * np.cos(a), -.22 - .052 * np.sin(a)) for a in np.linspace(0, np.pi * 1.1, 14)], [.0165] * 14, n=12, m=26), WOOD_ * 1.2, WOOD, "prop", rough=.4, share=.3, moves=True)
    n_ = 8; rings = []; T = np.linspace(0, 1, 14); A = np.arange(64) * 2 * np.pi / 64
    def skinU(t, a, o=0.0): rib = abs(np.cos(a * n_ / 2)) ** .7; r = (.30 * np.sin(t * 1.35) / np.sin(1.35)) * (1 - .10 * (1 - rib) * t) ; return g((r + o * .4) * np.cos(a), .34 + .215 * t ** 1.9 - .030 * (1 - rib) * t * t - o, (r + o * .4) * np.sin(a))
    rings = [[skinU(t, a, .009) for a in A] for t in np.maximum(T, .02)] + [[skinU(t, a) for a in A] for t in np.maximum(T[::-1], .02)]
    f.add(grid(rings), lambda P, N: VIOLET * (1 + .10 * noise(P, 9, 2)[:, None]) * np.where(np.abs(np.sin(np.arctan2(P[:, 2] - p[2], P[:, 0] - p[0]) * n_ / 2))[:, None] < .10, .55, 1), CLOTH, "prop", rough=.40, share=1.4, moves=True)
    for i in range(n_): a = i * 2 * np.pi / n_; f.add(ball(skinU(1.0, a, .004), V(.013, .013, .013), n=8), YEL, METAL, "prop", rough=.2, metal=.7, share=.05, moves=True)
    w_ = [[g(r * np.cos(a), .34 + .135 + .006 * np.sin(3 * a + r * 30), r * np.sin(a)) for a in A[::2]] for r in np.linspace(.02, .232, 7)]; f.add(grid(w_ + [[q - V(0, .02, 0) for q in w_[-1]], [q - V(0, .03, 0) for q in w_[0]]]), lambda P, N: WATER * (1 + .35 * smooth(.17, .24, np.hypot(P[:, 0] - p[0], P[:, 2] - p[2]))[:, None]), GLASS, "prop", rough=.05, share=.5, moves=True)
    b_ = g(.08, .490, .06); f.add(clay([ball(b_, V(.060, .030, .034), n=18), ball(b_ + V(.052, .026, 0), V(.027, .027, .025), n=14)], voxel=.005, soft=2), V(.94, .66, .06), LEATHER, "prop", rough=.3, share=.3, moves=True); f.add(ball(b_ + V(.080, .022, 0), V(.016, .007, .013), n=10), V(.86, .24, .03), LEATHER, "prop", rough=.3, share=.08, moves=True); [f.add(ball(b_ + V(.064, .036, .018 * k), V(.0055, .0055, .0055), n=8), V(.01, .01, .01), GLASS, "prop", rough=.1, share=.03, moves=True) for k in (1, -1)]      # it was there when she looked
    l0 = J["hand_l"] + V(.012, -.050, -.02); c0 = J["cloud"]; m0 = J["lead2"]          # a cloud on a lead
    f.add(tube([l0 + V(.01, -.05, 0), l0, m0, m0 * .5 + c0 * .5 + V(.03, 0, .02), c0 + V(0, -.02, 0)], [.0075] * 5, n=8, m=44), LEAD, LEATHER, lambda P: (lambda a, b: {"hand_l": 1 - a, "lead2": a * (1 - b), "cloud": a * b})(smooth(l0[1] + .02, m0[1] + .05, P[:, 1]), smooth(m0[1] + .20, c0[1] - .05, P[:, 1])), rough=.5, share=.35, moves=True)
    PUFF = [(0, .10, 0, .125), (.01, .075, .13, .098), (.01, .070, -.135, .100), (-.10, .075, .05, .100), (-.09, .06, -.07, .098), (.075, .055, .055, .082), (.075, .052, -.062, .082), (.0, .045, .215, .062), (0, .045, -.215, .064), (-.02, .17, .045, .078), (0, .03, 0, .10)]
    def flat_(P, N): q = c0[1] + .012; return np.stack([P[:, 0], np.where(P[:, 1] < q, q + (P[:, 1] - q) * .30, P[:, 1]), P[:, 2]], 1) + N * (.004 * noise(P, 16, 4))[:, None]
    f.add(clay([ball(c0 + V(x, y, z), V(r, r * .94, r), n=22) for x, y, z, r in PUFF], voxel=.0080, soft=4, shape=flat_), lambda P, N: CLOUDY * (V(.46, .50, .66) + (V(1, 1, 1) - V(.46, .50, .66)) * smooth(c0[1] - .01, c0[1] + .13, P[:, 1])[:, None]), CLOTH, "cloud", rough=.95, share=1.2, moves=True)
    for k in (1, -1):                                 # it is not in the mood
        e = c0 + V(.126, .072, .042 * k); n = V(1, -.1, .12 * k); n /= np.linalg.norm(n); r = .0275; f.eye(e, r, n, (.21, .15, .10), bone="cloud", wide=1.05); ln = rot((1, 0, 0), -15 * k) @ rot((0, 0, 1), 6) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(6, 78, 12)); f.add(turned(e, [(np.cos(q) * r * 1.11, np.sin(q) * r * 1.11) for q in a] + [(np.cos(a[-1]) * r * .97, r)], np.stack([u, ln, np.cross(u, ln)], 1), 24), CLOUDY * V(.62, .66, .80), CLOTH, "cloud", rough=.9, share=.25)
    f.add(tube([c0 + V(.150 - .8 * z * z * 2, .024 - 5.0 * z * z, z) for z in np.linspace(-.034, .034, 9)], np.interp(np.abs(np.linspace(-1, 1, 9)), [0, 1], [.0060, .0030]), n=8, m=20), V(.07, .09, .20), CLOTH, "cloud", rough=.8, share=.10)
print("built aurelia", f.build(os.path.join(ARGS[0], "aurelia.bin")), flush=True)

"""Shapi, who knows a shorter way (Iquitos). Measured off review/reference/shapi.   tools/build_models.sh sculpted shapi
blender -b --factory-startup --python-exit-code 1 --python tools/blender/shapi.py -- <folder> [bare]      bare: without lamp and thorn, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.50 / 114.0
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from his middle, height in the drawing, to his right
Y = lambda y: (116 - y) * S
BARK, DARK, HEAD, LIGHT, LEAF, LEAF2, HOOF, FUR, TOOTH, BERRY = V(.33, .235, .155), V(.075, .048, .040), V(.42, .30, .195), V(.56, .37, .25), V(.13, .44, .09), V(.24, .60, .13), V(.070, .045, .055), V(.33, .21, .12), V(.90, .82, .62), V(.72, .035, .025)

J = dict(root=V(0, 0, 0), hips=at(0, 84, 0), spine=at(0, 74, 0), chest=at(0, 62, 0), neck=at(0, 54, 0), head=at(0, 49, 0), cape1=at(-9, 56, 0), cape2=at(-10, 66, 0), cape3=at(-10, 76, 0), skirt_f=at(6, 80, 0), skirt_b=at(-6, 80, 0), hair=at(0, 17, 0), float=V(0, .95, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 59, 12 * z), "fore_" + q: at(-2.4, 70.4, 23 * z), "hand_" + q: at(1, 84.4, 30 * z), "leg_" + q: at(0, 85, 9.6 * z), "shin_" + q: at(2.4 * z, 96, 12.4 * z), "foot_" + q: at(0, 109, 12 * z), "ear_" + q: at(-4, 33, 24 * z)})
J["prop"] = at(2, 89, 32); J["lamp"] = at(2, 90.6, -32)
f = Figure(J, dict(ear_r="head", ear_l="head", lamp="hand_l"))
def wood(c, up=1.0, seed=0.0, deep=.0065):
    """Bark: furrows that run along, uneven, and the paint that knows where they are."""
    line = lambda P: np.sin(np.arctan2(P[:, 2], P[:, 0] + 1e-6) * 9 + 3.2 * noise(P * V(1, .45, 1), 6, seed)) ** 5
    return (lambda P, N: P - N * (deep * np.clip(line(P), -.2, 1) + .003 * noise(P, 16, seed))[:, None]), (lambda P, N: c * (1 + .12 * noise(P, 9, seed + 1)[:, None]) * (1 - .55 * np.clip(line(P), 0, 1))[:, None])
def leaf(base, way, face, long, wide, bone, col, bend=.25, seed=0):
    """One leaf: a midrib, two halves that dip towards it, curling away at the tip. way: where it grows, face: where its upper side looks."""
    way = way / np.linalg.norm(way); face = face - way * (face @ way); face /= np.linalg.norm(face); side = np.cross(way, face); rows = []
    for t in np.linspace(0, 1, 15):
        w = wide * .5 * np.sin(np.pi * min(1, t * .93 + .055) ** .82) ** .85 + .002; c = base + way * long * (t - .10 * bend * t * t) - face * long * bend * t * t * .7; th = .0062 * (1 - .5 * t); prof = [(-1, 0), (-.6, .10), (-.14, -.06), (0, .035), (.14, -.06), (.6, .10), (1, 0), (.6, .02), (0, -.12), (-.6, .02)]
        rows.append([c + side * u * w + face * (h * wide * .5 * (1 if i < 7 else 1) + (th if 0 < i < 6 else -th if i > 6 else 0)) for i, (u, h) in enumerate(prof)])
    def paint(P, N): u = np.abs((P - base) @ side) / (wide * .5); t = (P - base) @ way / long; vein = np.abs(np.sin((t * 6.5 - u * 1.5) * np.pi)) < .13; return col * (1 + .16 * np.sin(seed * 7.3) + .12 * noise(P, 20, seed)[:, None]) * np.where((u < .10) | (vein & (u < .85)), 1.55, 1.0)[:, None] * (1 - .28 * smooth(.35, 0, t))[:, None]
    f.add(grid(rows), paint, LEATHER, bone, rough=.42, share=.55, moves=True)

# ---- the trunk: a small tree with a knot where other people have a navel
trunk = lambda P: (lambda a, b: {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)})(smooth(Y(74), Y(64), P[:, 1]), smooth(Y(76), Y(84), P[:, 1]))
shape, paint = wood(BARK, seed=1)
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in ((49, -5, 6, 6), (54, -8.4, 9.6, 11), (62, -11.4, 13.8, 15), (70, -12.6, 15.6, 17), (79, -12.4, 14.6, 17), (86, -10.4, 12, 15), (92, -6, 6.4, 9.6))], 2.1)], voxel=.0072, soft=3, shape=shape), paint, WOOD, trunk, rough=.8, share=1.3)
f.add(tube([at(15.4, 68.6 + 3.4 * np.cos(a), .4 + 2.9 * np.sin(a)) for a in np.arange(12) * 2 * np.pi / 12], np.array([1.1, .9, 1.2, .8, 1.0, 1.2, .9, 1.1, .8, 1.2, 1.0, .9]) * S, n=10, m=36, closed=True), BARK * 1.25, WOOD, trunk, rough=.8, share=.35); f.add(ball(at(14.6, 68.6, .4), V(1.4, 3.0, 2.6) * S, n=16), DARK * .7, WOOD, trunk, rough=.9, share=.2)
for i in range(22):                                  # a skirt of leaves, two rows, and nobody asks
    a = 2 * np.pi * (i + .5 * (i % 2)) / 22; low = i % 2; c, s_ = np.cos(a), np.sin(a); b = at(13.0 * c + .3, 77.4 - 2.2 * low, 17.0 * s_) ; out = V(c, 0, s_); leaf(b, V(.34 * c, -1, .34 * s_), out + V(0, .3, 0), (.225 if low else .19) * (1 + .1 * np.sin(i * 5)), .105, "skirt_f" if c > .1 else "skirt_b" if c < -.1 else "hips", LEAF * (.85 if low else 1.12), bend=.14, seed=i)
f.add(tube([at(13.2 * np.cos(a) + .3, 77.6 + .8 * np.sin(3 * a), 17.2 * np.sin(a)) for a in np.arange(20) * 2 * np.pi / 20], [1.1 * S] * 20, n=8, m=60, closed=True, around=lambda k, a: 1 + .2 * np.sin(k * 260 + a)), LIGHT * .7, WOOD, "hips", rough=.8, share=.4)

# ---- the head: a big seed that grins
HD = [(11.6, -5, 5, 5), (13.4, -11, 10, 13), (18, -18, 16.6, 20.6), (25, -22.6, 23.4, 26.4), (32, -24, 26.2, 28.8), (39, -23, 26.4, 28.2), (45, -19.6, 24.4, 24.8), (50, -14, 19.4, 18.6), (54, -7, 11, 10), (56, -3, 4, 5)]
def width(y): y = np.asarray(y, float); return [np.interp(y, [r[0] for r in HD], [r[i] for r in HD]) for i in (1, 2, 3)]
def on_face(y, z, off=0.0): b, fr, w = width(y); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.1) ** (1 / 2.1) + off, y, z)
sh, pt = wood(HEAD, seed=4, deep=.0075); eyes = {k: on_face(29.4, 12.6 * k, -4.4) for k in (1, -1)}; ER = {1: 7.0 * S, -1: 8.0 * S}
def skull(P, N):
    Q = sh(P, N) if True else P; front = smooth(.12, .22, P[:, 0]) * (P[:, 1] > Y(53)) * (P[:, 1] < Y(20)); return P + (Q - P) * (1 - .85 * front)[:, None]
def seed_paint(P, N): front = smooth(.12, .22, P[:, 0]) * (P[:, 1] > Y(53)) * (P[:, 1] < Y(20)); a = pt(P, N); b = HEAD * (1 + .10 * noise(P, 9, 2)[:, None]); return a + (b - a) * (front * .8)[:, None]
brow = [tube([on_face(19.6, 4 * k, -.4), on_face(18.6, 12 * k, .2), on_face(21.6, 20 * k, -1.0)], np.array([1.5, 2.6, 1.4]) * S, n=14, m=16) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in HD], 2.1)] + [ball(on_face(38.4, 21.5 * k, -1.4), V(3.6, 3.4, 3.8) * S, n=20) for k in (1, -1)] + [ball(at(27.4, 37.0, 0), V(5.2, 4.0, 5.2) * S, n=26), ball(at(25.0, 33.2, 0), V(3, 3.6, 2.6) * S, n=20)] + brow, voxel=.0072, soft=3, shape=skull), seed_paint, WOOD, "head", rough=.7, share=2.0)
for k in (1, -1):
    e, r_ = eyes[k], ER[k]; n = V(1, .02, .22 * k); n /= np.linalg.norm(n); f.eye(e, r_, n, (.95, .56, .05), wide=.86)
    for lo, hi, ang, slant, tone in ((6, 67, 5, -15 if k > 0 else 13, .86),):
        ln = rot((1, 0, 0), slant) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); Lr = r_ * 1.11; f.add(turned(e, [(np.cos(q) * Lr, np.sin(q) * Lr) for q in a] + [(np.cos(a[-1]) * r_ * .97, np.sin(a[-1]) * r_ * 1.0)], np.stack([u, ln, np.cross(u, ln)], 1), 34), HEAD * tone, WOOD, "head", rough=.7, share=.7)
zs = np.linspace(-1, 1, 33); W_ = 21.5; top = lambda t: 44.2 - 4.6 * abs(t) ** 2.2; bot = lambda t: 53.4 - 13.8 * abs(t) ** 2.4 if abs(t) < .985 else top(t)
def patch(lo, hi, off, thick=1.0): return grid([[on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off) for k in np.linspace(0, 1, 7)] + [on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off - thick) for k in np.linspace(1, 0, 7)] for t in zs * .985])
f.add(patch(top, bot, 1.15, 2.6), V(.30, .022, .040), SKIN, "head", rough=.45, share=.6, fixed=True)
for lip, sgn in ((top, -.4), (bot, .4)): f.add(tube([on_face(lip(t) + sgn, t * W_, .95) for t in zs], np.interp(np.abs(zs), [0, .8, 1], [1.5, 1.2, .7]) * S, n=10, m=50), HEAD * .72, WOOD, "head", rough=.6, share=.45)
for i in range(7):                                   # teeth: none like the next
    t = -.78 + 1.56 * i / 6; y0 = top(t) - .2; h = (6.0, 7.2, 5.6, 7.6, 5.8, 7.4, 6.2)[i] * (1 - .34 * abs(t)); w = 2.9; rows = []
    for u in np.linspace(0, 1, 7): c = on_face(y0 + h * u, t * W_ + .7 * u * (1 if i % 2 else -1), 2.1 + .6 * np.sin(np.pi * u)); rows.append([c + V(np.cos(a) * 1.5 * (1 - u) ** .7, 0, np.sin(a) * w * (1 - u) ** .85) * S + V(0, 0, 1e-5) for a in np.arange(12) * 2 * np.pi / 12])
    f.add(grid(rows), TOOTH, STONE, "head", rough=.3, share=.40)
for i in (1, 3, 4): t = -.6 + .3 * i; c = on_face(bot(t) - .2, t * W_, 1.6); f.add(grid([[c + V(np.cos(a) * 1.3 * (1 - u), 3.6 * u, np.sin(a) * 2.2 * (1 - u) ** .9) * S + V(0, 0, 1e-5) for a in np.arange(10) * 2 * np.pi / 10] for u in np.linspace(0, .97, 5)]), TOOTH * .92, STONE, "head", rough=.3, share=.30)

# ---- ears like bats at dusk
for q, z in (("r", 1), ("l", -1)):
    A = [at(-1, 34, 25 * z), at(-2, 30.6, 33 * z), at(-5, 25.6, 41 * z), at(-8, 18.4, 47.6 * z)]; W = np.array([5.6, 7.4, 5.0, .7]) * S; C = spline([list(a) + [w] for a, w in zip(A, W)], 26); rows = []
    way = (A[-1] - A[0]) / np.linalg.norm(A[-1] - A[0]); side = np.cross(way, V(1, 0, 0)); side /= np.linalg.norm(side); fw = np.cross(side, way) ; fw = fw if fw[0] > 0 else -fw
    for x in C: w = x[3]; rows.append([x[:3] + side * w * np.cos(a) + fw * w * (.34 * np.sin(a) - (.42 * max(0, np.sin(a)) ** 2 * 1.0)) for a in np.arange(28) * 2 * np.pi / 28])
    inner = lambda P, N, fw=fw: np.where(((N @ fw) > .25)[:, None], LIGHT, HEAD * .95) * (1 + .10 * noise(P, 14, 3)[:, None])
    f.add(clay([grid(rows)], voxel=.0062, soft=2), inner, SKIN, "ear_" + q, rough=.65, share=.9)

# ---- a crown that has never been watered
for i in range(17):
    ring_, a = (0, 2 * np.pi * i / 7) if i < 7 else (1, 2 * np.pi * (i - 7 + .5) / 9) if i < 16 else (2, 0); c, s_ = np.cos(a), np.sin(a); spread, up, l, y, rad = ((.55, 1, .285, 13.6, 6.5), (1.0, .52, .255, 16.4, 13.5), (.0, 1, .29, 12.6, 0))[ring_]
    leaf(at(rad * c - .5, y, rad * 1.12 * s_), V(spread * c, up, spread * 1.05 * s_), V(-c * (1 - .75 * abs(s_)) + 1.0 * abs(s_), .5, -.45 * s_) if ring_ < 2 else V(1, 0, 0), l * (1 + .07 * np.sin(i * 4.1)), .185, "hair", LEAF2 if ring_ != 1 else LEAF * 1.15, bend=-.22, seed=i + 40)
for x, y, z, r in ((17.0, 17.0, -6.8, 3.2), (17.0, 17.2, 6.8, 2.8), (19.0, 19.4, .6, 2.1)): f.add(ball(at(x, y, z), r * S * V(1, 1, 1), n=22), BERRY, GLASS, "hair", rough=.12, share=.4)

# ---- arms like roots, fingers like more roots
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 3.4 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.12, .12, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .16); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    gnarl = lambda P, N, d=d: P + N * (.004 * noise(P, 14, 6))[:, None]
    f.add(clay([tube([a_ + V(0, .01, -.045 * z), a_, a_ * .5 + e * .5, e, e * .5 + w * .5, w, w + d * 1.4 * S], R_([4.2, 5.0, 3.9, 4.3, 3.5, 3.0, 3.1]), n=24, m=46), ball(e + V(-.022, .004, .012 * z), V(.034, .036, .036), n=14)], voxel=.0066, soft=2, shape=gnarl), paint, WOOD, arm, rough=.8, share=1.0, shade=.6, moves=True)
    fist = [tube([w - d * 1.2 * S, w + d * 1.2 * S], R_([2.9, 3.2]), n=18, m=8), ball(h, R_((3.8, 3.7, 2.7)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .90), (-.5, 1.05), (.5, 1.05), (1.5, .92)): fist.append(tube([h + (d * .8 + u * 1.95 * o_) * S, h + (d * 5.2 * l_ + u * 2.05 * o_ - c_ * .4) * S, h + (d * 7.6 * l_ + u * 2.0 * o_ + c_ * 1.8) * S, h + (d * 6.8 * l_ + u * 1.9 * o_ + c_ * 4.8) * S], R_([1.15, 1.4, 1.15, .55]), n=12, m=20))
    fist.append(tube([h + (u * 2.6 - d * 1.6 + c_ * 1.0) * S, h + (u * 4.9 + d * .8 + c_ * 2.6) * S, h + (u * 3.9 + d * 3.6 + c_ * 4.6) * S], R_([1.5, 1.45, .6]), n=12, m=16)); f.add(clay(fist, voxel=.0046, soft=1), lambda P, N: BARK * 1.12 * (1 + .12 * noise(P, 22, 1)[:, None]), WOOD, "hand_" + q, rough=.75, share=1.0, shade=.6, moves=True)
    if q == "r": s1 = np.cross(d, V(1, 0, 0)); s1 /= np.linalg.norm(s1); s2 = np.cross(d, s1); f.add(tube([w - d * (3.4 + 1.5 * np.sin(2 * t)) * S + (np.cos(t) * s1 + np.sin(t) * s2) * 3.9 * S for t in np.arange(14) * 2 * np.pi / 14], [.75 * S] * 14, n=8, m=30, closed=True), LEAF * .8, WOOD, "fore_r", rough=.7, share=.25, moves=True); leaf(w - d * 3 * S + V(.045, .01, .02), V(.5, .7, .5), V(1, 0, .4), .085, .05, "fore_r", LEAF2, seed=80)

# ---- one leg ends in a foot
X = lambda x, y, dz=0.0: at(x, y, 12 + dz)
legw = lambda q: (lambda P: {"leg_" + q: 1 - smooth(Y(93), Y(99), P[:, 1]), "shin_" + q: smooth(Y(93), Y(99), P[:, 1])})
f.add(clay([tube([at(0, 82, 8), at(1.6, 89, 11), at(2.6, 96, 12.8), at(.2, 104, 12.2), at(0, 109, 12)], np.array([6.4, 6.0, 4.8, 3.9, 3.9]) * S, n=24, m=30), ball(at(5.6, 95.4, 13), V(2.4, 2.8, 2.8) * S, n=14)], voxel=.0068, soft=2, shape=gnarl), paint, WOOD, legw("r"), rough=.8, share=.7, shade=.7)
f.add(clay([ball(X(-.6, 110.2), V(6.8, 5.8, 7.0) * S, n=20), ball(X(8.8, 111.4), V(10.8, 5.0, 8.2) * S, n=26)] + [ball(X(19.6 - .30 * i * i, 112.6 + .14 * i, -6.0 + 3.1 * i), V(4.2 - .3 * i, 3.2 - .2 * i, 2.2 - .1 * i + (.4 if i == 0 else 0)) * S, n=14) for i in range(5)], voxel=.0066, soft=2, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .003), P[:, 2]], 1)), lambda P, N: BARK * 1.12 * (1 + .12 * noise(P, 16, 1)[:, None]), WOOD, "foot_r", rough=.75, share=.9, shade=.7)
for i in range(5): f.add(ball(X(22.6 - .30 * i * i - .28 * i, 111.2 + .34 * i, -6.0 + 3.1 * i), V(1.5, 1.1, 1.4 - .1 * i) * S, rot((0, 0, 1), -30), n=10), TOOTH * .85, SKIN, "foot_r", rough=.4, share=.15)
# ---- the other one does not, and it points the other way
X = lambda x, y, dz=0.0: at(x, y, -12 + dz)
def shaggy(P, N): return P + N * (.008 * np.sin(np.arctan2(P[:, 2] + 12 * S, P[:, 0]) * 11 + P[:, 1] * 40) * np.abs(np.sin(P[:, 1] * 46)) )[:, None] * smooth(Y(88), Y(94), P[:, 1])[:, None]
f.add(clay([tube([at(0, 82, -8), at(-1.4, 89, -11), at(-4.0, 95.6, -12.6), at(-1.6, 102, -12), at(-2, 106.4, -12)], np.array([6.4, 6.2, 5.2, 4.4, 5.4]) * S, n=26, m=30)], voxel=.0066, soft=1, shape=shaggy), lambda P, N: (BARK + (FUR - BARK) * smooth(Y(87), Y(93), P[:, 1])[:, None]) * (1 + .22 * np.sin(np.arctan2(P[:, 2] + 12 * S, P[:, 0]) * 22 + P[:, 1] * 60))[:, None], HAIR, legw("l"), rough=.85, share=.9, shade=.7)
for k in (1, -1):
    H = [(102.0, -6.6, 4.6, 4.0), (106, -8.6, 5.4, 4.5), (111, -13.0, 6.2, 4.9), (116, -18.2, 6.6, 5.2)]; f.add(clay([grid([[X((b + fr) / 2 + (fr - b) / 2 * np.cos(a), y, (2.6 + .09 * (y - 102)) * k + w * np.sin(a) * (.80 + .2 * np.cos(a) ** 2)) for a in np.arange(28) * 2 * np.pi / 28] for y, b, fr, w in H])], voxel=.0062, soft=2, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .003), P[:, 2]], 1)), lambda P, N: HOOF * (1 + .5 * smooth(.02, .09, P[:, 1]) + .15 * np.sin(P[:, 1] * 300))[:, None], STONE, "foot_l", rough=.16, share=.5, shade=.7)

if not BARE:
    p = J["prop"]; L = spline([(0, -.075, 0, .015), (0, .05, 0, .024), (.006, .20, 0, .021), (.030, .36, 0, .012), (.066, .47, 0, .002)], 40)          # a thorn as long as his arm
    f.add(clay([tube(p + L[:, :3], L[:, 3], n=16, m=50)] + [grid([[p + V(.004, .16 + .09 * i, 0) + V((.020 + .055 * u) * s_, .035 * u, 0) + V(0, np.cos(a), np.sin(a)) * .013 * (1 - u) for a in np.arange(10) * 2 * np.pi / 10] for u in np.linspace(0, .97, 6)]) for i, s_ in enumerate((-1, 1))], voxel=.0052, soft=1), lambda P, N: (DARK * 1.6 + (LIGHT - DARK) * smooth(p[1] + .10, p[1] + .46, P[:, 1])[:, None]) * (1 + .12 * noise(P, 30, 2)[:, None]), WOOD, "prop", rough=.4, share=1.0, moves=True)
    f.add(tube([p + V(.027 * np.cos(t), -.03 + .10 * t / 18.8, .027 * np.sin(t)) for t in np.linspace(0, 18.8, 40)], [.008] * 40, n=8, m=80), LEAF * .75, CLOTH, "prop", rough=.8, share=.4, moves=True)
    l = J["lamp"]; g = lambda x, y, z=0.0: l + V(x, y, z); IRON = V(.085, .095, .14)          # the lamp of somebody who is still looking for it
    f.add(tube([g(.0, .012 - .004, 0) + V(0, -.05 + .056 * np.cos(a), .058 * np.sin(a)) for a in np.linspace(-2.2, 2.2, 15)], [.0065] * 15, n=8, m=36), V(.50, .52, .58), METAL, "lamp", rough=.3, metal=.7, share=.3, moves=True)
    f.add(turned(g(0, -.085), [(.012, .020), (.010, .040), (-.008, .074), (-.026, .078), (-.032, .060)], None, 32), IRON, METAL, "lamp", rough=.4, metal=.35, share=.4, moves=True); f.add(turned(g(0, -.275), [(.022, .058), (.018, .078), (-.008, .082), (-.020, .074), (-.021, .010)], None, 32), IRON, METAL, "lamp", rough=.4, metal=.35, share=.4, moves=True)
    f.add(turned(g(0, -.186), [(.072, .050), (.050, .058), (0, .062), (-.050, .058), (-.072, .050)], None, 32), V(1.0, .80, .36), GLOW, "lamp", rough=.3, glow=.9, share=.4, moves=True); [f.add(tube([g(.060 * np.cos(a), -.105, .060 * np.sin(a)), g(.069 * np.cos(a), -.186, .069 * np.sin(a)), g(.062 * np.cos(a), -.262, .062 * np.sin(a))], [.0055] * 3, n=8, m=10), IRON, METAL, "lamp", rough=.4, metal=.35, share=.15, moves=True) for a in np.arange(4) * np.pi / 2 + .4]
print("built shapi", f.build(os.path.join(ARGS[0], "shapi.bin")), flush=True)
